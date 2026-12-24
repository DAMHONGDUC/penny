import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// Why a Secure Enclave call did not return a value.
enum SecureEnclaveFailure {
  /// No Secure Enclave (the simulator): the sync uses `devUnlock`, for listed accounts.
  unavailable,

  /// The key is gone (reinstall, or one made by an older version): sign in again to register a new one.
  missing,
  failed,
}

final class SecureEnclaveException implements Exception {
  const SecureEnclaveException(this.failure, this.message);

  final SecureEnclaveFailure failure;
  final String message;

  @override
  String toString() => 'SecureEnclaveException(${failure.name}: $message)';
}

/// The cloud-mode device key (PLAN.md §2.1) through the `penny/secure_enclave` channel:
/// the Secure Enclave on iOS, the Android Keystore on Android.
abstract final class SecureEnclave {
  static const MethodChannel _channel = MethodChannel('penny/secure_enclave');

  static Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'deviceKey/support', 'could not check for the Secure Enclave', error, stackTrace);

      return false;
    }
  }

  /// A new key, replacing any old one; returns the public key as X9.63 (65 bytes).
  static Future<Uint8List> createKey() => _call('createKey', const <String, Object?>{});

  static Future<void> deleteKey() async {
    try {
      await _channel.invokeMethod<void>('deleteKey');
      AppLogger.special(LogFlow.lock, 'deviceKey/delete', 'device key deleted');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'deviceKey/delete', 'could not delete the device key', error, stackTrace);
      rethrow;
    }
  }

  /// A DER ECDSA P-256 signature of [nonce]. Never prompts: the app lock decides whether to ask for Face ID first.
  static Future<Uint8List> sign(Uint8List nonce) => _call('sign', <String, Object?>{'nonce': nonce});

  static Future<bool> verifyLocal(Uint8List nonce, Uint8List signature) async {
    try {
      final bool valid = await _channel.invokeMethod<bool>('verifyLocal', <String, Object?>{'nonce': nonce, 'signature': signature}) ?? false;

      AppLogger.info(LogFlow.lock, 'deviceKey/verify', 'signature checked on this phone', <String, Object?>{'valid': valid});

      return valid;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'deviceKey/verify', 'could not check the signature', error, stackTrace);

      return false;
    }
  }

  static Future<Uint8List> _call(String method, Map<String, Object?> arguments) async {
    try {
      final Uint8List? bytes = await _channel.invokeMethod<Uint8List>(method, arguments);

      if (bytes == null) throw SecureEnclaveException(SecureEnclaveFailure.failed, '$method returned nothing');
      AppLogger.info(LogFlow.lock, 'deviceKey/$method', 'the Secure Enclave answered', <String, Object?>{'bytes': bytes.length});

      return bytes;
    } on PlatformException catch (error, stackTrace) {
      final SecureEnclaveFailure failure = SecureEnclaveFailure.values.asNameMap()[error.code] ?? SecureEnclaveFailure.failed;

      AppLogger.warning(LogFlow.lock, 'deviceKey/${method}Refused', 'the phone refused the device key request', <String, Object?>{'failure': failure.name, 'message': error.message, 'stack': stackTrace.toString()});
      throw SecureEnclaveException(failure, error.message ?? error.code);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'deviceKey/$method', 'could not use the device key', error, stackTrace);
      rethrow;
    }
  }
}
