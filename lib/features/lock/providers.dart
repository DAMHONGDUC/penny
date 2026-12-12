import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/firebase_boot.dart';
import '../../core/logging/app_logger.dart';
import '../account/domain/account_gateway.dart';
import '../account/providers.dart';
import '../storage_mode/domain/storage_mode.dart';
import '../storage_mode/providers.dart';
import 'data/cloud_unlock_gate.dart';
import 'data/local_auth_gate.dart';
import 'domain/biometric_gate.dart';
import 'domain/server_unlock.dart';

/// Null until Firebase has started; the storage screen also uses it to register the device at sign-in.
final Provider<CloudUnlockGate?> cloudUnlockGateProvider = Provider<CloudUnlockGate?>(
  (Ref ref) => ref.watch(cloudReadyProvider)
      ? CloudUnlockGate(
          auth: FirebaseAuth.instance,
          functions: FirebaseFunctions.instanceFor(region: FirebaseBoot.functionsRegion),
          firestore: FirebaseFirestore.instance,
          preferences: ref.read(preferencesProvider),
        )
      : null,
);

/// The server unlock while cloud mode is on, else null.
final Provider<ServerUnlock?> serverUnlockProvider = Provider<ServerUnlock?>(
  (Ref ref) => ref.watch(storageModeProvider) == StorageMode.cloud ? ref.watch(cloudUnlockGateProvider) : null,
);

/// Cloud mode unlocks through the server challenge (§2.1); phone-only mode through `local_auth` (§2.3).
final Provider<BiometricGate> biometricGateProvider = Provider<BiometricGate>((Ref ref) {
  final CloudUnlockGate? cloud = ref.watch(cloudUnlockGateProvider);

  return cloud != null && ref.watch(storageModeProvider) == StorageMode.cloud ? cloud : LocalAuthGate();
});

final NotifierProvider<LockController, LockState> lockProvider = NotifierProvider<LockController, LockState>(LockController.new);

final class LockState {
  const LockState({required this.enabled, required this.locked, this.needsSignIn = false});

  final bool enabled;
  final bool locked;

  /// Cloud mode: the device key is gone; the lock screen asks for Apple / Google sign-in instead of Face ID.
  final bool needsSignIn;

  LockState copyWith({bool? enabled, bool? locked, bool? needsSignIn}) =>
      LockState(enabled: enabled ?? this.enabled, locked: locked ?? this.locked, needsSignIn: needsSignIn ?? this.needsSignIn);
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

    ref.listen<AsyncValue<String?>>(accountUidProvider, (AsyncValue<String?>? before, AsyncValue<String?> now) => _accountChanged(before?.value, now.value));

    return LockState(enabled: enabled, locked: enabled);
  }

  /// Cloud mode signed out under the app (token revoked, account removed elsewhere): lock and ask for
  /// a sign-in rather than fall back to the device data. Leaving cloud mode resets the mode first.
  void _accountChanged(String? before, String? now) {
    if (before == null || now != null || ref.read(serverUnlockProvider) == null) return;
    state = state.copyWith(enabled: true, locked: true, needsSignIn: true);
    AppLogger.warning(LogFlow.lock, 'cloud account signed out', <String, Object?>{'uid': before});
  }

  Future<bool> unlock(String reason) async {
    final ServerUnlock? server = ref.read(serverUnlockProvider);

    if (server != null) return _settle('unlock', await server.unlock(reason));
    final bool confirmed = await ref.read(biometricGateProvider).confirm(reason);

    if (confirmed) state = state.copyWith(locked: false);
    AppLogger.info(LogFlow.lock, 'unlock', <String, Object?>{'confirmed': confirmed});

    return confirmed;
  }

  /// Cloud mode after the key was lost: sign in with the same account, register a new key, unlock.
  Future<CloudUnlockOutcome> signInAgain(AccountProvider provider, String reason) async {
    final ServerUnlock? server = ref.read(serverUnlockProvider);
    final AccountGateway? accounts = ref.read(accountGatewayProvider);

    if (server == null || accounts == null) {
      AppLogger.warning(LogFlow.lock, 'sign in again: not in cloud mode', <String, Object?>{'server': server != null, 'accounts': accounts != null});

      return CloudUnlockOutcome.failed;
    }
    final CloudUnlockOutcome outcome = await server.signInAgain(accounts, provider, reason);

    _settle('sign in again', outcome);

    return outcome;
  }

  bool _settle(String action, CloudUnlockOutcome outcome) {
    if (outcome.opened) {
      state = state.copyWith(locked: false, needsSignIn: false);
    } else if (outcome == CloudUnlockOutcome.needsSignIn) {
      state = state.copyWith(needsSignIn: true);
    }
    AppLogger.info(LogFlow.lock, action, <String, Object?>{'outcome': outcome.name});

    return outcome.opened;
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
