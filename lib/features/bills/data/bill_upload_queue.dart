import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/preference_keys.dart';
import '../../../core/logging/app_logger.dart';

/// Bill photos whose cloud copy has not landed yet, per account, so a photo saved offline is sent
/// on a later open and never to another account signed in on this phone.
final class BillUploadQueue {
  const BillUploadQueue(this._preferences);

  final SharedPreferences _preferences;

  List<String> pending(String uid) => _preferences.getStringList(PreferenceKeys.billUploadQueue(uid)) ?? <String>[];

  Future<void> add(String uid, String relativePath) async {
    final List<String> paths = pending(uid);

    if (paths.contains(relativePath)) return;
    await _write(uid, <String>[...paths, relativePath]);
  }

  Future<void> remove(String uid, String relativePath) async {
    final List<String> paths = pending(uid);

    if (!paths.contains(relativePath)) return;
    await _write(uid, <String>[...paths]..remove(relativePath));
  }

  Future<void> _write(String uid, List<String> paths) async {
    try {
      await _preferences.setStringList(PreferenceKeys.billUploadQueue(uid), paths);
      AppLogger.info(LogFlow.bills, 'uploadQueue/save', 'list of waiting bill photos saved', <String, Object?>{'uid': uid, 'pending': paths.length});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'uploadQueue/save', 'could not save the list of waiting bill photos', error, stackTrace, <String, Object?>{'uid': uid, 'pending': paths.length});
    }
  }
}
