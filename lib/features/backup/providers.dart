import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import '../../core/platform/os_backup.dart';
import '../categories/providers.dart';
import 'data/backup_files.dart';
import 'data/local_backup_service.dart';
import 'domain/backup_service.dart';

final Provider<BackupService> backupServiceProvider = Provider<BackupService>((Ref ref) => LocalBackupService(ref.watch(databaseProvider)));

/// When this device last made a backup file; null until the first one.
final NotifierProvider<LastBackupController, DateTime?> lastBackupProvider = NotifierProvider<LastBackupController, DateTime?>(LastBackupController.new);

final class LastBackupController extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    final int? millis = ref.read(preferencesProvider).getInt(PreferenceKeys.lastBackupAt);

    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> markNow() async {
    final DateTime now = DateTime.now();

    try {
      await ref.read(preferencesProvider).setInt(PreferenceKeys.lastBackupAt, now.millisecondsSinceEpoch);
      state = now;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.backup, 'last backup time not saved', error, stackTrace);
      rethrow;
    }
  }
}

/// Whether iPhone backups carry Penny's data; off unless the user turns it on.
final NotifierProvider<OsBackupController, bool> osBackupProvider = NotifierProvider<OsBackupController, bool>(OsBackupController.new);

final class OsBackupController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.osBackup) ?? false;

  /// Flags the folder first, so the switch never shows a state the files are not in.
  Future<void> set(bool included) async {
    await OsBackup.setIncluded(included);
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.osBackup, included);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.backup, 'os backup choice not saved', error, stackTrace, <String, Object?>{'included': included});
    }
    state = included;
  }
}

final Provider<DataActions> dataActionsProvider = Provider<DataActions>(DataActions.new);

/// Backup, restore and delete-all: each ends by forgetting which months were prepared.
final class DataActions {
  const DataActions(this._ref);

  final Ref _ref;

  Future<void> exportAndShare(String password) async {
    final Uint8List bytes = await _ref.read(backupServiceProvider).export(password);

    await BackupFiles.share(bytes);
    await _ref.read(lastBackupProvider.notifier).markNow();
  }

  /// How many transactions came back.
  Future<int> restore(Uint8List bytes, String password) async {
    final int count = await _ref.read(backupServiceProvider).restore(bytes, password);

    _ref.invalidate(monthReadyProvider);

    return count;
  }

  Future<void> deleteAll() async {
    try {
      await _ref.read(databaseProvider).wipe(fixedBills: true);
      _ref.invalidate(monthReadyProvider);
      AppLogger.info(LogFlow.settings, 'delete all');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'delete all failed', error, stackTrace);
      rethrow;
    }
  }
}
