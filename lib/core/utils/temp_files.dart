import 'dart:io';

import '../logging/app_logger.dart';

/// The working copies a camera or picker leaves in the app's temporary folder.
abstract final class TempFiles {
  /// A failure is only logged: the file is in a folder iOS and Android empty themselves.
  static Future<void> delete(String path) async {
    try {
      final File file = File(path);

      if (await file.exists()) await file.delete();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'photo/clear', 'could not delete a temporary photo', error, stackTrace);
    }
  }
}
