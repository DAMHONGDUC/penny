import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/logging/app_logger.dart';
import '../categories/providers.dart';
import 'data/backup_files.dart';
import 'data/local_backup_service.dart';
import 'domain/backup_service.dart';

final Provider<BackupService> backupServiceProvider = Provider<BackupService>((Ref ref) => LocalBackupService(ref.watch(databaseProvider)));

final Provider<DataActions> dataActionsProvider = Provider<DataActions>(DataActions.new);

/// Backup, restore and delete-all: each ends by forgetting which months were prepared.
final class DataActions {
  const DataActions(this._ref);

  final Ref _ref;

  Future<void> exportAndShare(String password) async {
    final Uint8List bytes = await _ref.read(backupServiceProvider).export(password);

    await BackupFiles.share(bytes);
  }

  /// How many transactions came back.
  Future<int> restore(Uint8List bytes, String password) async {
    final int count = await _ref.read(backupServiceProvider).restore(bytes, password);

    _ref.invalidate(monthReadyProvider);

    return count;
  }

  Future<void> deleteAll() async {
    try {
      await _ref.read(databaseProvider).wipe();
      _ref.invalidate(monthReadyProvider);
      AppLogger.info(LogFlow.settings, 'delete all');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'delete all failed', error, stackTrace);
      rethrow;
    }
  }
}
