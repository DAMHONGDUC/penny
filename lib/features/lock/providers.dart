import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import 'data/local_auth_gate.dart';
import 'domain/biometric_gate.dart';

/// The app lock is always the device's own (`local_auth`, PLAN.md §2.3); signing in for sync does not change it.
final Provider<BiometricGate> biometricGateProvider = Provider<BiometricGate>((Ref ref) => LocalAuthGate());

final NotifierProvider<LockController, LockState> lockProvider = NotifierProvider<LockController, LockState>(LockController.new);

final class LockState {
  const LockState({required this.enabled, required this.locked});

  final bool enabled;
  final bool locked;

  LockState copyWith({bool? enabled, bool? locked}) => LockState(enabled: enabled ?? this.enabled, locked: locked ?? this.locked);
}

/// Locks on launch and after the app was away longer than [relockAfter], when the user turned the lock on.
class LockController extends Notifier<LockState> {
  static const Duration relockAfter = Duration(minutes: 5);

  DateTime? _pausedAt;

  @override
  LockState build() {
    final bool enabled = ref.read(preferencesProvider).getBool(PreferenceKeys.biometricLock) ?? false;

    return LockState(enabled: enabled, locked: enabled);
  }

  Future<bool> unlock(String reason) async {
    final bool confirmed = await ref.read(biometricGateProvider).confirm(reason);

    if (confirmed) state = state.copyWith(locked: false);
    AppLogger.special(LogFlow.lock, 'app/unlock', 'unlock attempted', <String, Object?>{'confirmed': confirmed});

    return confirmed;
  }

  /// Turning the lock on asks for a confirmation first, so a user cannot lock themselves out.
  Future<bool> setEnabled(bool enabled, String reason) async {
    if (enabled) {
      final bool available = await ref.read(biometricGateProvider).isAvailable();

      if (!available || !await ref.read(biometricGateProvider).confirm(reason)) return false;
    }
    await ref.read(preferencesProvider).setBool(PreferenceKeys.biometricLock, enabled);
    state = LockState(enabled: enabled, locked: false);
    AppLogger.special(LogFlow.lock, 'settings/enable', 'app lock switched on or off', <String, Object?>{'enabled': enabled});

    return true;
  }

  /// For an action behind the lock: true at once when the lock is off, so nobody who left it off is ever asked.
  /// Without a [reason] there is no one to ask, and a lock that is on refuses.
  Future<bool> confirmIfEnabled(String? reason) async {
    if (!state.enabled) return true;
    if (reason == null) return false;

    return ref.read(biometricGateProvider).confirm(reason);
  }

  void appPaused() => _pausedAt = DateTime.now();

  void appResumed() {
    final DateTime? pausedAt = _pausedAt;

    _pausedAt = null;
    if (!state.enabled || pausedAt == null) return;
    if (DateTime.now().difference(pausedAt) >= relockAfter) {
      state = state.copyWith(locked: true);
      AppLogger.special(LogFlow.lock, 'app/relock', 'app locked again after being away', <String, Object?>{'awayMinutes': DateTime.now().difference(pausedAt).inMinutes});
    }
  }
}
