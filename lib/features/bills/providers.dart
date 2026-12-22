import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';

/// Bill photos, taken, shown and synced; off for now (owner's call, 2026-12-22). Photos already saved stay on the phone.
/// Turning it on also needs the Storage bucket: `billPhotosInCloud` in firebase/functions and "storage" in firebase.json.
final Provider<bool> billPhotosProvider = Provider<bool>((Ref ref) => false);

/// Whether new bill photos are also copied to the "Penny" album; off by default (PLAN.md §2.6).
final NotifierProvider<BillAlbumController, bool> billAlbumProvider = NotifierProvider<BillAlbumController, bool>(BillAlbumController.new);

final class BillAlbumController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.billAlbum) ?? false;

  Future<void> set(bool on) async {
    state = on;
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.billAlbum, on);
      AppLogger.info(LogFlow.bills, 'album/choose', 'copying bill photos to the album switched on or off', <String, Object?>{'on': on});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'album/choose', 'could not save the album choice', error, stackTrace, <String, Object?>{'on': on});
    }
  }
}
