import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/user_store.dart';
import '../../core/logging/app_logger.dart';
import '../storage_mode/providers.dart';
import 'data/bill_cloud.dart';

/// The signed-in user's photo folder in cloud mode; null in phone-only mode and with sample data.
final Provider<BillCloud?> billCloudProvider = Provider<BillCloud?>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? null : FirebaseBillCloud(FirebaseStorage.instance, store.uid);
});

/// Whether new bill photos are also copied to the "Penny" album; off by default (PLAN.md §2.6).
final NotifierProvider<BillAlbumController, bool> billAlbumProvider = NotifierProvider<BillAlbumController, bool>(BillAlbumController.new);

final class BillAlbumController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.billAlbum) ?? false;

  Future<void> set(bool on) async {
    state = on;
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.billAlbum, on);
      AppLogger.info(LogFlow.bills, 'album choice', <String, Object?>{'on': on});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'album choice not saved', error, stackTrace, <String, Object?>{'on': on});
    }
  }
}
