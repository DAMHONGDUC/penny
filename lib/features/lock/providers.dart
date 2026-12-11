import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/firebase_boot.dart';
import '../../core/logging/app_logger.dart';
import '../storage_mode/domain/storage_mode.dart';
import '../storage_mode/providers.dart';
import 'data/cloud_unlock_gate.dart';
import 'data/local_auth_gate.dart';
import 'domain/biometric_gate.dart';

/// Null until Firebase has started; the storage screen also uses it to register the device at sign-in.
final Provider<CloudUnlockGate?> cloudUnlockGateProvider = Provider<CloudUnlockGate?>(
  (Ref ref) => ref.watch(cloudReadyProvider)
      ? CloudUnlockGate(
          auth: FirebaseAuth.instance,
          functions: FirebaseFunctions.instanceFor(region: CloudUnlockGate.region),
          firestore: FirebaseFirestore.instance,
          preferences: ref.read(preferencesProvider),
        )
      : null,
);

/// Cloud mode unlocks through the server challenge (§2.1); phone-only mode through `local_auth` (§2.3).
final Provider<BiometricGate> biometricGateProvider = Provider<BiometricGate>((Ref ref) {
  final CloudUnlockGate? cloud = ref.watch(cloudUnlockGateProvider);

  return cloud != null && ref.watch(storageModeProvider) == StorageMode.cloud ? cloud : LocalAuthGate();
});

final NotifierProvider<LockController, LockState> lockProvider = NotifierProvider<LockController, LockState>(LockController.new);

final class LockState {
  const LockState({required this.enabled, required this.locked});

  final bool enabled;
  final bool locked;

  LockState copyWith({bool? enabled, bool? locked}) => LockState(enabled: enabled ?? this.enabled, locked: locked ?? this.locked);
}

/// Locks on launch and after the app was away longer than [relockAfter].
class LockController extends Notifier<LockState> {
  static const Duration relockAfter = Duration(minutes: 5);

  DateTime? _pausedAt;

  @override
  LockState build() {
    // Cloud mode always locks: each unlock renews the claims the Firestore rules need.
    final bool cloud = ref.read(cloudReadyProvider) && ref.read(storageModeProvider) == StorageMode.cloud;
    final bool enabled = cloud || (ref.read(preferencesProvider).getBool(PreferenceKeys.biometricLock) ?? false);

    return LockState(enabled: enabled, locked: enabled);
  }

  Future<bool> unlock(String reason) async {
    final bool confirmed = await ref.read(biometricGateProvider).confirm(reason);

    if (confirmed) state = state.copyWith(locked: false);
    AppLogger.info(LogFlow.lock, 'unlock', <String, Object?>{'confirmed': confirmed});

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
    AppLogger.info(LogFlow.lock, 'set enabled', <String, Object?>{'enabled': enabled});

    return true;
  }

  void appPaused() => _pausedAt = DateTime.now();

  void appResumed() {
    final DateTime? pausedAt = _pausedAt;

    _pausedAt = null;
    if (!state.enabled || pausedAt == null) return;
    if (DateTime.now().difference(pausedAt) >= relockAfter) {
      state = state.copyWith(locked: true);
      AppLogger.info(LogFlow.lock, 'relock', <String, Object?>{'awayMinutes': DateTime.now().difference(pausedAt).inMinutes});
    }
  }
}
