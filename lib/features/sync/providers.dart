import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/firebase_boot.dart';
import '../../core/firebase/user_store.dart';
import '../../core/logging/app_logger.dart';
import '../account/domain/account_gateway.dart';
import '../account/providers.dart';
import '../bills/data/bill_cloud.dart';
import '../bills/providers.dart';
import '../lock/providers.dart';
import '../quick_note/providers.dart';
import '../transactions/providers.dart';
import 'data/cloud_unlock_gate.dart';
import 'data/local_changes.dart';
import 'data/sync_service.dart';
import 'domain/cloud_unlock_outcome.dart';
import 'domain/sync_state.dart';

/// Null until Firebase has started.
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

final NotifierProvider<SyncController, SyncState> syncProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);

/// Offline first: the app always reads and writes the device database.
/// Signed in, it syncs every [every] while open and on return, and on "Sync now".
class SyncController extends Notifier<SyncState> {
  static const Duration every = Duration(hours: 6);
  static const Duration checkEvery = Duration(minutes: 15);

  bool _busy = false;

  /// Set while signed in; a run only starts then.
  LocalChanges? _changes;

  SharedPreferences get _preferences => ref.read(preferencesProvider);

  @override
  SyncState build() {
    final String? uid = ref.watch(accountUidProvider).value;
    final bool demo = ref.watch(demoDataProvider);
    final CloudUnlockGate? gate = ref.watch(cloudUnlockGateProvider);
    final String? stored = _preferences.getString(PreferenceKeys.syncAt);
    final DateTime? lastAt = stored == null ? null : DateTime.tryParse(stored);

    if (uid == null || demo || gate == null) return SyncState(status: SyncStatus.off, lastAt: lastAt);

    final LocalChanges changes = LocalChanges(ref.watch(databaseProvider), _preferences);
    final Timer timer = Timer.periodic(checkEvery, (Timer _) => unawaited(syncIfDue()));

    _changes = changes;
    ref.onDispose(() {
      timer.cancel();
      unawaited(changes.cancel());
    });
    unawaited(Future<void>(syncIfDue));

    return SyncState(status: SyncStatus.idle, lastAt: lastAt);
  }

  /// On launch, every [checkEvery] and when the app comes back: syncs once [every] has passed. Never
  /// asks for Face ID; with the app lock on, claims that ran out leave [SyncStatus.needsUnlock] for "Sync now".
  Future<void> syncIfDue() async {
    final DateTime? lastAt = state.lastAt;

    if (state.status == SyncStatus.off) return;
    // Turning the app lock off lets a waiting sync go on.
    if (state.status == SyncStatus.needsUnlock && ref.read(lockProvider).enabled) return;
    if (lastAt != null && DateTime.now().difference(lastAt) < every) return;
    await _run();
  }

  /// "Sync now": asks for Face ID with [reason] when the claims ran out and the app lock is on.
  Future<SyncOutcome> syncNow(String reason) => _run(reason: reason);

  /// Sign in, register this device, then the first sync. Records already on the device are kept and merged.
  Future<SyncOutcome> signIn(AccountProvider provider, String reason) async {
    final AccountGateway? accounts = ref.read(accountGatewayProvider);
    final CloudUnlockGate? gate = ref.read(cloudUnlockGateProvider);

    if (accounts == null || gate == null) return SyncOutcome.failed;
    try {
      if (await accounts.signIn(provider) == null) return SyncOutcome.cancelled;
      await gate.register();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'session/signIn', 'could not sign in to sync', error, stackTrace, <String, Object?>{'provider': provider.name});
      await _leave();

      return SyncOutcome.failed;
    }

    return _run(reason: reason);
  }

  /// The data stays on this device and in the cloud; only the link between them goes.
  Future<void> signOut() => _leave();

  /// False when the user closed the sign-in sheet; throws when the server refused.
  /// The device data stays, except the quick note chat.
  Future<bool> deleteAccount() async {
    final AccountGateway? accounts = ref.read(accountGatewayProvider);

    if (accounts == null || !await accounts.deleteAccount()) return false;
    await _clearChat();
    await _leave();

    return true;
  }

  Future<void> _clearChat() async {
    try {
      await ref.read(noteMessageRepositoryProvider).clear();
    } catch (_) {
      // Logged by the repository; the account is already gone, so the sign-out goes on.
    }
  }

  Future<SyncOutcome> _run({String? reason}) async {
    final String? uid = ref.read(accountUidProvider).value;
    final CloudUnlockGate? gate = ref.read(cloudUnlockGateProvider);
    final LocalChanges? changes = _changes;

    if (_busy || uid == null || gate == null || changes == null || state.status == SyncStatus.off) return SyncOutcome.failed;
    _busy = true;
    state = state.copyWith(status: SyncStatus.running);
    try {
      if (!await gate.claimsFresh()) {
        if (!await ref.read(lockProvider.notifier).confirmIfEnabled(reason)) {
          state = state.copyWith(status: SyncStatus.needsUnlock);

          return SyncOutcome.cancelled;
        }
        final CloudUnlockOutcome unlocked = await gate.unlock();

        if (unlocked != CloudUnlockOutcome.unlocked) return await _unlockFailed(unlocked);
      }
      await SyncService(
        ref.read(databaseProvider),
        UserStore(FirebaseFirestore.instance, uid),
        _preferences,
        changes,
        photos: ref.read(billPhotoStoreProvider),
        cloud: ref.read(billPhotosProvider) ? FirebaseBillCloud(FirebaseStorage.instance, uid) : null,
      ).run();
      final DateTime now = DateTime.now();

      await _preferences.setString(PreferenceKeys.syncAt, now.toIso8601String());
      state = SyncState(status: SyncStatus.idle, lastAt: now);

      return SyncOutcome.synced;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'run/finish', 'could not finish the sync', error, stackTrace, <String, Object?>{'uid': uid, 'manual': reason != null});
      state = state.copyWith(status: SyncStatus.failed);

      return SyncOutcome.failed;
    } finally {
      _busy = false;
    }
  }

  Future<SyncOutcome> _unlockFailed(CloudUnlockOutcome unlocked) async {
    AppLogger.warning(LogFlow.sync, 'run/notUnlocked', 'sync skipped, the cloud is still locked', <String, Object?>{'outcome': unlocked.name});
    switch (unlocked) {
      case CloudUnlockOutcome.needsSignIn:
        // The device key is gone: sign out, so the next sign-in makes a new one.
        await _leave();

        return SyncOutcome.needsSignIn;
      case CloudUnlockOutcome.offline:
        state = state.copyWith(status: SyncStatus.failed);

        return SyncOutcome.offline;
      case CloudUnlockOutcome.unlocked || CloudUnlockOutcome.failed:
        state = state.copyWith(status: SyncStatus.failed);

        return SyncOutcome.failed;
    }
  }

  /// Forget the device key and the account; the next sign-in, maybe another account, starts with a merge.
  Future<void> _leave() async {
    try {
      await ref.read(cloudUnlockGateProvider)?.forget();
      await ref.read(accountGatewayProvider)?.signOut();
      for (final String key in <String>[PreferenceKeys.syncRev, PreferenceKeys.syncDirty, PreferenceKeys.syncAt]) {
        await _preferences.remove(key);
      }
      AppLogger.special(LogFlow.sync, 'session/signOut', 'signed out of sync');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'session/signOut', 'could not sign out of sync', error, stackTrace);
      rethrow;
    }
  }
}
