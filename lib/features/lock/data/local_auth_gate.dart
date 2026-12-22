import 'package:local_auth/local_auth.dart';

import '../../../core/logging/app_logger.dart';
import '../domain/biometric_gate.dart';

/// Local-only mode lock (PLAN.md §2.3): an OS check, no server, no key bound to biometrics.
final class LocalAuthGate implements BiometricGate {
  LocalAuthGate([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      final bool supported = await _auth.isDeviceSupported();

      AppLogger.info(LogFlow.lock, 'biometric/support', 'checked whether the phone has Face ID or a passcode', <String, Object?>{'supported': supported});

      return supported;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'biometric/support', 'could not check for Face ID or a passcode', error, stackTrace);

      return false;
    }
  }

  @override
  Future<bool> confirm(String reason) async {
    try {
      final bool confirmed = await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);

      AppLogger.info(LogFlow.lock, 'biometric/confirm', 'Face ID or passcode prompt answered', <String, Object?>{'confirmed': confirmed});

      return confirmed;
    } catch (error, stackTrace) {
      // Lockout and missing enrolment land here; the lock screen offers another try.
      AppLogger.warning(LogFlow.lock, 'biometric/confirmRefused', 'the phone refused the Face ID or passcode prompt', <String, Object?>{'error': error.toString(), 'stack': stackTrace.toString()});

      return false;
    }
  }
}
