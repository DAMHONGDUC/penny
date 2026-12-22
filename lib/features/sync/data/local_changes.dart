import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/preference_keys.dart';
import '../../../core/db/app_database.dart';

/// Remembers that the device database changed since the last sync, changes made while a sync runs included.
/// Only what the sync itself writes, through [apply], does not count.
final class LocalChanges {
  LocalChanges(this._db, this._preferences) {
    _updates = _db.tableUpdates().listen((Object? _) => _onUpdate());
  }

  final AppDatabase _db;
  final SharedPreferences _preferences;
  late final StreamSubscription<Object?> _updates;

  /// The next update is the sync's own: a transaction reports all its tables in one.
  bool _own = false;
  bool _duringSync = false;

  /// Unknown counts as changed: a merge never loses records, a wrong "clean" could.
  bool get dirty => _preferences.getBool(PreferenceKeys.syncDirty) ?? true;

  /// Waits for updates still on their way, so a change from just before the sync is not taken for one made during it.
  Future<void> syncStarted() async {
    await _delivered();
    _duringSync = false;
  }

  /// What changed while the sync ran is not in it, so the device stays dirty for the next one.
  Future<void> syncFinished() => _preferences.setBool(PreferenceKeys.syncDirty, _duringSync);

  /// Runs the sync's own writes in one transaction. [write] is told whether the user changed anything since the sync
  /// started; nothing else can write until it is done.
  Future<void> apply(Future<void> Function(bool changed) write) async {
    try {
      await _db.transaction(() async {
        await _delivered();
        await write(_duringSync);
        _own = true;
      });
      await _delivered();
    } finally {
      _own = false;
    }
  }

  Future<void> cancel() => _updates.cancel();

  /// Updates arrive a few microtasks after their write; a timer turn lets them in.
  static Future<void> _delivered() => Future<void>.delayed(Duration.zero);

  void _onUpdate() {
    if (_own) {
      _own = false;

      return;
    }
    _duringSync = true;
    unawaited(_preferences.setBool(PreferenceKeys.syncDirty, true));
  }
}
