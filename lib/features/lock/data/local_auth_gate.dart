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

      AppLogger.info(LogFlow.lock, 'biometric/support', <String, Object?>{'supported': supported});

      return supported;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.lock, 'biometric/support', error, stackTrace);

      return false;
    }
  }

  @override
  Future<bool> confirm(String reason) async {
    try {
      final bool confirmed = await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);

      AppLogger.info(LogFlow.lock, 'biometric/confirm', <String, Object?>{'confirmed': confirmed});

      return confirmed;
    } catch (error, stackTrace) {
      // Lockout and missing enrolment land here; the lock screen offers another try.
      AppLogger.warning(LogFlow.lock, 'biometric/confirmRefused', <String, Object?>{'error': error.toString(), 'stack': stackTrace.toString()});

      return false;
    }
  }
}
