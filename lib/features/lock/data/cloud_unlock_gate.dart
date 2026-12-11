import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/preference_keys.dart';
import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/platform/secure_enclave.dart';
import '../../../core/utils/id_utils.dart';
import '../domain/biometric_gate.dart';

/// Cloud-mode unlock (PLAN.md §2.1): Face ID signs a server nonce with the Secure Enclave key and the
/// server answers with a custom token whose claims open the Firestore rules. Offline, the signature is
/// checked on the device and the session turns read-only until the next server unlock.
final class CloudUnlockGate implements BiometricGate {
  CloudUnlockGate({required this._auth, required this._functions, required this._firestore, required this._preferences});

  /// Where the functions run (`firebase/functions/src/index.ts`).
  static const String region = 'asia-southeast1';
  static const String issueChallenge = 'issueChallenge';
  static const String verifySignature = 'verifySignature';
  static const String devUnlock = 'devUnlock';
  static const int localNonceBytes = 32;

  /// Network failures that fall back to the offline unlock.
  static const Set<String> offlineCodes = <String>{'unavailable', 'deadline-exceeded'};

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;
  final FirebaseFirestore _firestore;
  final SharedPreferences _preferences;

  String? get deviceId => _preferences.getString(PreferenceKeys.cloudDeviceId);

  /// Right after Apple / Google sign-in: a new device key, its public half in `devices/{deviceId}`.
  /// On the simulator there is no key; that device unlocks through `devUnlock` on penny-dev.
  Future<void> register() async {
    final String? uid = _auth.currentUser?.uid;
    final String id = deviceId ?? IdUtils.newId();

    if (uid == null) throw StateError('register needs a signed-in account');
    try {
      final String? publicKey = await SecureEnclave.isAvailable() ? base64Encode(await SecureEnclave.createKey()) : null;

      await UserStore(_firestore, uid).devices.doc(id).set(<String, Object?>{
        'publicKey': publicKey,
        'name': Platform.operatingSystem,
        'createdAt': CloudTime.write(DateTime.now()),
      });
      await _preferences.setString(PreferenceKeys.cloudDeviceId, id);
      AppLogger.info(LogFlow.lock, 'device registered', <String, Object?>{'uid': uid, 'device': id, 'key': publicKey != null});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'device register failed', error, stackTrace, <String, Object?>{'uid': uid, 'device': id});
      rethrow;
    }
  }

  @override
  Future<bool> isAvailable() async => _auth.currentUser != null && deviceId != null;

  @override
  Future<bool> confirm(String reason) async {
    final String? id = deviceId;
    final String? uid = _auth.currentUser?.uid;

    if (id == null || uid == null) {
      AppLogger.warning(LogFlow.lock, 'cloud unlock: no device or account', <String, Object?>{'device': id, 'uid': uid});

      return false;
    }
    try {
      final String token = await SecureEnclave.isAvailable() ? await _serverToken(id, reason) : await _devToken(id);

      await _auth.signInWithCustomToken(token);
      CloudWrite.readOnly = false;
      AppLogger.info(LogFlow.lock, 'cloud unlock', <String, Object?>{'uid': uid, 'device': id});

      return true;
    } on SecureEnclaveException catch (error) {
      // Cancelled: the lock screen offers another try. Missing: the key is gone and needs a new sign-in.
      AppLogger.warning(LogFlow.lock, 'cloud unlock: key refused', <String, Object?>{'failure': error.failure.name, 'message': error.message});

      return false;
    } on FirebaseFunctionsException catch (error, stackTrace) {
      if (offlineCodes.contains(error.code)) {
        AppLogger.info(LogFlow.lock, 'cloud unlock offline', <String, Object?>{'code': error.code});

        return _offline(reason);
      }
      AppLogger.error(LogFlow.lock, 'cloud unlock refused', error, stackTrace, <String, Object?>{'code': error.code, 'device': id});

      return false;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'cloud unlock failed', error, stackTrace, <String, Object?>{'device': id});

      return false;
    }
  }

  Future<String> _serverToken(String id, String reason) async {
    final Map<String, Object?> challenge = await _call(issueChallenge, <String, Object?>{'deviceId': id});
    final Uint8List signature = await SecureEnclave.sign(base64Decode(challenge['nonce']! as String), reason: reason);
    final Map<String, Object?> answer = await _call(verifySignature, <String, Object?>{
      'challengeId': challenge['challengeId'],
      'signature': base64Encode(signature),
    });

    return answer['token']! as String;
  }

  Future<String> _devToken(String id) async => (await _call(devUnlock, <String, Object?>{'deviceId': id}))['token']! as String;

  Future<Map<String, Object?>> _call(String name, Map<String, Object?> data) async {
    final HttpsCallableResult<Object?> result = await _functions.httpsCallable(name).call<Object?>(data);

    return Map<String, Object?>.from(result.data! as Map<Object?, Object?>);
  }

  /// Face ID signs a local nonce and the device checks it with its own public key; writes stay off.
  Future<bool> _offline(String reason) async {
    final Random random = Random.secure();
    final Uint8List nonce = Uint8List.fromList(List<int>.generate(localNonceBytes, (int _) => random.nextInt(256)));

    try {
      final bool valid = await SecureEnclave.verifyLocal(nonce, await SecureEnclave.sign(nonce, reason: reason));

      if (valid) CloudWrite.readOnly = true;
      AppLogger.info(LogFlow.lock, 'offline unlock', <String, Object?>{'valid': valid});

      return valid;
    } on SecureEnclaveException catch (error) {
      AppLogger.warning(LogFlow.lock, 'offline unlock refused', <String, Object?>{'failure': error.failure.name, 'message': error.message});

      return false;
    }
  }
}
