import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/bootstrap/core_providers.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../account/domain/account_gateway.dart';
import '../../account/providers.dart';
import '../../bills/data/bill_cloud.dart';
import '../../bills/providers.dart';
import '../../lock/data/cloud_unlock_gate.dart';
import '../../lock/domain/server_unlock.dart';
import '../../lock/providers.dart';
import '../../transactions/providers.dart';
import '../domain/storage_mode.dart';
import '../providers.dart';
import 'data_migration.dart';

/// How moving data between the device and the cloud ended.
enum MoveOutcome { moved, cancelled, notUnlocked, failed }

/// Account actions from Settings: move the data either way, sign out, delete the account.
final class CloudSession {
  const CloudSession(this._ref);

  final Ref _ref;

  AccountGateway get _accounts => _ref.read(accountGatewayProvider) ?? (throw StateError('Firebase is not set up'));

  CloudUnlockGate get _gate => _ref.read(cloudUnlockGateProvider) ?? (throw StateError('Firebase is not set up'));

  /// Sign in, register this device, unlock through the server, copy the device data up, then switch.
  /// The device copy stays as it was; only the mode changes.
  Future<MoveOutcome> moveToCloud(AccountProvider provider, String reason) async {
    try {
      final String? uid = await _accounts.signIn(provider);

      if (uid == null) return MoveOutcome.cancelled;
      await _gate.register();
      final CloudUnlockOutcome unlocked = await _gate.unlock(reason);

      // An offline unlock gives no claims, and the rules would refuse the copy.
      if (unlocked != CloudUnlockOutcome.unlocked) {
        AppLogger.warning(LogFlow.storageMode, 'move to cloud: not unlocked', <String, Object?>{'outcome': unlocked.name});
        await _leaveHalfway();

        return unlocked == CloudUnlockOutcome.cancelled ? MoveOutcome.cancelled : MoveOutcome.notUnlocked;
      }
      await DataMigration(
        _ref.read(databaseProvider),
        UserStore(FirebaseFirestore.instance, uid),
        photos: _ref.read(billPhotoStoreProvider),
        cloud: FirebaseBillCloud(FirebaseStorage.instance, uid),
      ).toCloud();
      await _ref.read(storageModeProvider.notifier).choose(StorageMode.cloud);

      return MoveOutcome.moved;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'move to cloud failed', error, stackTrace, <String, Object?>{'provider': provider.name});
      await _leaveHalfway();

      return MoveOutcome.failed;
    }
  }

  /// A move that stopped after sign-in: still phone-only, so leave no account or key behind.
  Future<void> _leaveHalfway() async {
    try {
      await _gate.forget();
      await _accounts.signOut();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'move to cloud cleanup failed', error, stackTrace);
    }
  }

  /// Copy the cloud data over the device data, switch to phone-only, then leave the account.
  /// The cloud copy is kept; deleting it is "Delete account".
  Future<MoveOutcome> moveToDevice() async {
    final UserStore? store = _ref.read(cloudStoreProvider);

    if (store == null) {
      AppLogger.warning(LogFlow.storageMode, 'move to device: no cloud store');

      return MoveOutcome.failed;
    }
    try {
      await DataMigration(_ref.read(databaseProvider), store, photos: _ref.read(billPhotoStoreProvider), cloud: _ref.read(billCloudProvider)).toDevice();
      await _ref.read(storageModeProvider.notifier).choose(StorageMode.local);
      await _accounts.signOut();
      await _gate.forget();

      return MoveOutcome.moved;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'move to device failed', error, stackTrace, <String, Object?>{'uid': store.uid});

      return MoveOutcome.failed;
    }
  }

  /// The data stays in the cloud; the router goes back to the first-launch choice.
  /// The mode goes first, so the lock does not read the sign-out as a lost session.
  Future<void> signOut() async {
    await _ref.read(storageModeProvider.notifier).reset();
    await _gate.forget();
    await _accounts.signOut();
  }

  /// False when the user closed the sign-in sheet; throws when the server refused.
  Future<bool> deleteAccount() async {
    if (!await _accounts.deleteAccount()) return false;
    await _ref.read(storageModeProvider.notifier).reset();
    await _gate.forget();
    await _accounts.signOut();

    return true;
  }
}
