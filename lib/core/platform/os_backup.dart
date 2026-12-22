import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// Whether iCloud and computer backups carry the app's Documents folder (database and bill photos). Off by default, so a backup never holds a ledger the user did not choose to copy.
abstract final class OsBackup {
  static const MethodChannel _channel = MethodChannel('penny/os_backup');

  static Future<void> setIncluded(bool included) async {
    try {
      await _channel.invokeMethod<void>('setIncluded', included);
      AppLogger.info(LogFlow.settings, 'os backup', <String, Object?>{'included': included});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'os backup not set', error, stackTrace, <String, Object?>{'included': included});
      rethrow;
    }
  }
}
