import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/user_store.dart';
import '../../core/logging/app_logger.dart';
import '../account/providers.dart';
import 'data/cloud_session.dart';
import 'domain/storage_mode.dart';

final Provider<CloudSession> cloudSessionProvider = Provider<CloudSession>(CloudSession.new);

final NotifierProvider<StorageModeController, StorageMode?> storageModeProvider =
    NotifierProvider<StorageModeController, StorageMode?>(StorageModeController.new);

/// Where every repository reads and writes: the signed-in user's Firestore paths, or null for the
/// on-device database. Sample data always stays on the device.
final Provider<UserStore?> cloudStoreProvider = Provider<UserStore?>((Ref ref) {
  if (ref.watch(demoDataProvider) || ref.watch(storageModeProvider) != StorageMode.cloud) return null;
  final String? uid = ref.watch(accountUidProvider).value;

  return uid == null ? null : UserStore(FirebaseFirestore.instance, uid);
});

/// The chosen storage mode, kept in preferences (a device choice, not user data).
class StorageModeController extends Notifier<StorageMode?> {
  @override
  StorageMode? build() {
    final String? stored = ref.read(preferencesProvider).getString(PreferenceKeys.storageMode);

    return stored == null ? null : StorageMode.values.asNameMap()[stored];
  }

  Future<void> choose(StorageMode mode) async {
    final SharedPreferences preferences = ref.read(preferencesProvider);

    try {
      await preferences.setString(PreferenceKeys.storageMode, mode.name);
      state = mode;
      AppLogger.info(LogFlow.storageMode, 'choose', <String, Object?>{'mode': mode.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'choose failed', error, stackTrace, <String, Object?>{'mode': mode.name});
      rethrow;
    }
  }

  /// After signing out or deleting the account: the router shows the first-launch choice again.
  Future<void> reset() async {
    try {
      await ref.read(preferencesProvider).remove(PreferenceKeys.storageMode);
      state = null;
      AppLogger.info(LogFlow.storageMode, 'reset');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'reset failed', error, stackTrace);
      rethrow;
    }
  }
}
