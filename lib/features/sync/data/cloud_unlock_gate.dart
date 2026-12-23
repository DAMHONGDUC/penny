import 'dart:convert';
import 'dart:io';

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
import '../domain/cloud_unlock_outcome.dart';
import 'data_copier.dart';

/// The server unlock the sync needs: Face ID signs a server nonce, the server returns a token opening the rules for 30 days.
/// Asked for only when those claims are missing or about to run out.
final class CloudUnlockGate {
  CloudUnlockGate({required this._auth, required this._functions, required this._firestore, required this._preferences});

  static const String issueChallenge = 'issueChallenge';
  static const String verifySignature = 'verifySignature';
  static const String devUnlock = 'devUnlock';

  /// The rules accept claims for 30 days; a day less leaves room for a slow clock.
  static const Duration claimsLifetime = Duration(days: 29);

  /// `verifySignature`'s message when the signature does not match the registered key.
  static const String signatureRefused = 'signature';

  /// Network failures: the unlock waits for the next sync.
  static const Set<String> offlineCodes = <String>{'unavailable', 'deadline-exceeded'};

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;
  final FirebaseFirestore _firestore;
  final SharedPreferences _preferences;

  String? get deviceId => _preferences.getString(PreferenceKeys.cloudDeviceId);

  /// Right after Apple / Google sign-in: a new device key, its public half in `devices/{deviceId}`.
  /// On the simulator there is no key; that device unlocks through `devUnlock`, for the accounts listed in `config/simulator`.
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
      }).timeout(DataCopier.commitTimeout);
      await _preferences.setString(PreferenceKeys.cloudDeviceId, id);
      AppLogger.info(LogFlow.sync, 'device/register', 'device registered for sync', <String, Object?>{'uid': uid, 'device': id, 'key': publicKey != null});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'device/register', 'could not register the device for sync', error, stackTrace, <String, Object?>{'uid': uid, 'device': id});
      rethrow;
    }
  }

  /// Signing out on this device: the key goes with the account.
  Future<void> forget() async {
    final String? id = deviceId;

    try {
      if (await SecureEnclave.isAvailable()) await SecureEnclave.deleteKey();
      await _preferences.remove(PreferenceKeys.cloudDeviceId);
      AppLogger.special(LogFlow.sync, 'device/forget', 'device removed from sync', <String, Object?>{'device': id});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'device/forget', 'could not remove the device from sync', error, stackTrace, <String, Object?>{'device': id});
      rethrow;
    }
  }

  /// Whether this session still carries unlock claims the rules accept; false offline too.
  Future<bool> claimsFresh() async {
    final User? user = _auth.currentUser;

    if (user == null || deviceId == null) return false;
    try {
      final Object? unlockedAt = (await user.getIdTokenResult()).claims?['unlockedAt'];

      return unlockedAt is num && DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(unlockedAt.toInt() * 1000)) < claimsLifetime;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'cloudUnlock/checkClaims', 'could not check whether the cloud is unlocked', error, stackTrace, <String, Object?>{'device': deviceId});

      return false;
    }
  }

  Future<CloudUnlockOutcome> unlock(String reason) async {
    final String? id = deviceId;
    final String? uid = _auth.currentUser?.uid;

    if (id == null || uid == null) {
      AppLogger.warning(LogFlow.sync, 'cloudUnlock/noDevice', 'cloud not unlocked, no registered device or account', <String, Object?>{'device': id, 'uid': uid});

      return CloudUnlockOutcome.needsSignIn;
    }
    try {
      final String token = await SecureEnclave.isAvailable() ? await _serverToken(id, reason) : await _devToken(id);

      await _auth.signInWithCustomToken(token);
      AppLogger.info(LogFlow.sync, 'cloudUnlock/unlock', 'cloud data unlocked', <String, Object?>{'uid': uid, 'device': id});

      return CloudUnlockOutcome.unlocked;
    } on SecureEnclaveException catch (error, stackTrace) {
      final Map<String, Object?> data = <String, Object?>{'failure': error.failure.name, 'message': error.message};

      // Closing the Face ID prompt is a choice, not a failure.
      if (error.failure == SecureEnclaveFailure.cancelled) {
        AppLogger.special(LogFlow.sync, 'cloudUnlock/cancelled', 'cloud not unlocked, Face ID was closed', data);
      } else {
        AppLogger.error(LogFlow.sync, 'cloudUnlock/keyRefused', 'cloud not unlocked, the device key was refused', error, stackTrace, data);
      }

      return outcomeForKey(error.failure);
    } on FirebaseFunctionsException catch (error, stackTrace) {
      if (offlineCodes.contains(error.code)) {
        AppLogger.special(LogFlow.sync, 'cloudUnlock/offline', 'cloud not unlocked, the phone is offline', <String, Object?>{'code': error.code});

        return CloudUnlockOutcome.offline;
      }
      AppLogger.error(LogFlow.sync, 'cloudUnlock/unlock', 'could not unlock the cloud data', error, stackTrace, <String, Object?>{'code': error.code, 'device': id});

      return outcomeForServer(error.code, error.message);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'cloudUnlock/unlock', 'could not unlock the cloud data', error, stackTrace, <String, Object?>{'device': id});

      return CloudUnlockOutcome.failed;
    }
  }

  /// A key that is gone needs a new sign-in; a closed prompt is just another try.
  static CloudUnlockOutcome outcomeForKey(SecureEnclaveFailure failure) => switch (failure) {
        SecureEnclaveFailure.missing => CloudUnlockOutcome.needsSignIn,
        SecureEnclaveFailure.cancelled => CloudUnlockOutcome.cancelled,
        SecureEnclaveFailure.unavailable || SecureEnclaveFailure.notEnrolled || SecureEnclaveFailure.failed => CloudUnlockOutcome.failed,
      };

  /// The functions' refusals (`firebase/functions/src/index.ts`): an unknown device or a signature
  /// that no longer matches its stored key both mean this device must register again.
  static CloudUnlockOutcome outcomeForServer(String code, String? message) => switch (code) {
        'failed-precondition' => CloudUnlockOutcome.needsSignIn,
        'permission-denied' when message == signatureRefused => CloudUnlockOutcome.needsSignIn,
        'unauthenticated' => CloudUnlockOutcome.needsSignIn,
        _ => CloudUnlockOutcome.failed,
      };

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

}
