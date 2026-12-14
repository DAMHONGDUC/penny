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
import '../transactions/providers.dart';
import 'data/cloud_unlock_gate.dart';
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

/// Offline first: the app always reads and writes the device database. Signed in, the data syncs with
/// the account's cloud copy every [every] (checked while the app is open and when it comes back) and
/// whenever the user taps "Sync now".
class SyncController extends Notifier<SyncState> {
  static const Duration every = Duration(hours: 6);
  static const Duration checkEvery = Duration(minutes: 15);

  bool _busy = false;

  SharedPreferences get _preferences => ref.read(preferencesProvider);

  @override
  SyncState build() {
    final String? uid = ref.watch(accountUidProvider).value;
    final bool demo = ref.watch(demoDataProvider);
    final CloudUnlockGate? gate = ref.watch(cloudUnlockGateProvider);
    final String? stored = _preferences.getString(PreferenceKeys.syncAt);
    final DateTime? lastAt = stored == null ? null : DateTime.tryParse(stored);

    if (uid == null || demo || gate == null) return SyncState(status: SyncStatus.off, lastAt: lastAt);

    // Any write outside a sync marks the device changed; the sync's own writes are skipped.
    final StreamSubscription<Object?> changes = ref.watch(databaseProvider).tableUpdates().listen((Object? _) {
      if (!_busy) unawaited(_preferences.setBool(PreferenceKeys.syncDirty, true));
    });
    final Timer timer = Timer.periodic(checkEvery, (Timer _) => unawaited(syncIfDue()));

    ref.onDispose(() {
      timer.cancel();
      unawaited(changes.cancel());
    });
    unawaited(Future<void>(syncIfDue));

    return SyncState(status: SyncStatus.idle, lastAt: lastAt);
  }

  /// On launch, every [checkEvery] and when the app comes back: syncs once [every] has passed. Never
  /// asks for Face ID; claims that ran out leave [SyncStatus.needsUnlock] for "Sync now".
  Future<void> syncIfDue() async {
    final DateTime? lastAt = state.lastAt;

    if (state.status == SyncStatus.off || state.status == SyncStatus.needsUnlock) return;
    if (lastAt != null && DateTime.now().difference(lastAt) < every) return;
    await _run();
  }

  /// "Sync now": asks for Face ID with [reason] when the claims ran out.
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
      AppLogger.error(LogFlow.sync, 'sign in failed', error, stackTrace, <String, Object?>{'provider': provider.name});
      await _leave();

      return SyncOutcome.failed;
    }

    return _run(reason: reason);
  }

  /// The data stays on this device and in the cloud; only the link between them goes.
  Future<void> signOut() => _leave();

  /// False when the user closed the sign-in sheet; throws when the server refused. The device data stays.
  Future<bool> deleteAccount() async {
    final AccountGateway? accounts = ref.read(accountGatewayProvider);

    if (accounts == null || !await accounts.deleteAccount()) return false;
    await _leave();

    return true;
  }

  Future<SyncOutcome> _run({String? reason}) async {
    final String? uid = ref.read(accountUidProvider).value;
    final CloudUnlockGate? gate = ref.read(cloudUnlockGateProvider);

    if (_busy || uid == null || gate == null || state.status == SyncStatus.off) return SyncOutcome.failed;
    _busy = true;
    state = state.copyWith(status: SyncStatus.running);
    try {
      if (!await gate.claimsFresh()) {
        if (reason == null) {
          state = state.copyWith(status: SyncStatus.needsUnlock);

          return SyncOutcome.cancelled;
        }
        final CloudUnlockOutcome unlocked = await gate.unlock(reason);

        if (unlocked != CloudUnlockOutcome.unlocked) return await _unlockFailed(unlocked);
      }
      await SyncService(
        ref.read(databaseProvider),
        UserStore(FirebaseFirestore.instance, uid),
        _preferences,
        photos: ref.read(billPhotoStoreProvider),
        cloud: FirebaseBillCloud(FirebaseStorage.instance, uid),
      ).run();
      // The copy's own table updates arrive after it; let them pass while still busy.
      await Future<void>.delayed(Duration.zero);
      final DateTime now = DateTime.now();

      await _preferences.setString(PreferenceKeys.syncAt, now.toIso8601String());
      state = SyncState(status: SyncStatus.idle, lastAt: now);

      return SyncOutcome.synced;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'sync failed', error, stackTrace, <String, Object?>{'uid': uid, 'manual': reason != null});
      state = state.copyWith(status: SyncStatus.failed);

      return SyncOutcome.failed;
    } finally {
      _busy = false;
    }
  }

  Future<SyncOutcome> _unlockFailed(CloudUnlockOutcome unlocked) async {
    AppLogger.warning(LogFlow.sync, 'sync not unlocked', <String, Object?>{'outcome': unlocked.name});
    switch (unlocked) {
      case CloudUnlockOutcome.needsSignIn:
        // The device key is gone: sign out, so the next sign-in makes a new one.
        await _leave();

        return SyncOutcome.needsSignIn;
      case CloudUnlockOutcome.cancelled:
        state = state.copyWith(status: SyncStatus.needsUnlock);

        return SyncOutcome.cancelled;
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
      AppLogger.info(LogFlow.sync, 'signed out');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'sign out failed', error, stackTrace);
      rethrow;
    }
  }
}
