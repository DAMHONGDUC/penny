import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/preference_keys.dart';
import '../../../core/db/app_database.dart';
import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../bills/data/bill_cloud.dart';
import '../../bills/data/bill_photo_store.dart';
import 'data_copier.dart';
import '../domain/sync_plan.dart';

/// One sync between the device database (always the one the app reads) and the signed-in user's
/// cloud copy. The cloud's user document carries a revision every upload bumps; [SyncPlan] picks
/// upload, download, merge or nothing from it, this device's last revision and its dirty flag.
final class SyncService {
  SyncService(AppDatabase db, this._store, this._preferences, {BillPhotoStore? photos, BillCloud? cloud})
      : _copier = DataCopier(db, _store, photos: photos, cloud: cloud);

  /// Fields on the cloud user document.
  static const String revField = 'syncRev';
  static const String syncedAtField = 'syncedAt';

  final UserStore _store;
  final SharedPreferences _preferences;
  final DataCopier _copier;

  int get localRev => _preferences.getInt(PreferenceKeys.syncRev) ?? 0;

  /// Unknown counts as changed: a merge never loses records, a wrong "clean" could.
  bool get dirty => _preferences.getBool(PreferenceKeys.syncDirty) ?? true;

  Future<SyncAction> run() async {
    final DocumentSnapshot<Map<String, Object?>> user = await _store.user.get(const GetOptions(source: Source.server));
    final int cloudRev = (user.data()?[revField] as num?)?.toInt() ?? 0;
    final SyncAction action = SyncPlan.decide(localRev: localRev, cloudRev: cloudRev, dirty: dirty);
    int rev = cloudRev;

    AppLogger.info(LogFlow.sync, 'sync start', <String, Object?>{'uid': _store.uid, 'local': localRev, 'cloud': cloudRev, 'dirty': dirty, 'action': action.name});
    switch (action) {
      case SyncAction.nothing:
        break;
      case SyncAction.download:
        await _copier.toDevice();
      case SyncAction.upload:
        await _copier.toCloud(prune: true);
        rev = await _bump(cloudRev);
      case SyncAction.merge:
        await _copier.mergeIntoDevice();
        await _copier.toCloud(prune: true);
        rev = await _bump(cloudRev);
    }
    await _preferences.setInt(PreferenceKeys.syncRev, rev);
    await _preferences.setBool(PreferenceKeys.syncDirty, false);
    AppLogger.info(LogFlow.sync, 'sync done', <String, Object?>{'uid': _store.uid, 'action': action.name, 'rev': rev});

    return action;
  }

  Future<int> _bump(int cloudRev) async {
    final int next = cloudRev + 1;

    await _store.user
        .set(<String, Object?>{revField: next, syncedAtField: CloudTime.write(DateTime.now())}, SetOptions(merge: true))
        .timeout(DataCopier.commitTimeout);

    return next;
  }
}
