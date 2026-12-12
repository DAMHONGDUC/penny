import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/logging/app_logger.dart';

/// Hands a backup to the share sheet and reads one back from Files.
final class BackupFiles {
  static const String extension = 'penny';
  static final DateFormat _stamp = DateFormat('yyyyMMdd-HHmm');

  /// Writes to the temp folder (the OS clears it) and opens the share sheet.
  static Future<void> share(Uint8List bytes) async {
    try {
      final Directory folder = await getTemporaryDirectory();
      final File file = File(p.join(folder.path, 'penny-${_stamp.format(DateTime.now())}.$extension'));

      await file.writeAsBytes(bytes, flush: true);
      final ShareResult result = await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(file.path)]));

      AppLogger.info(LogFlow.backup, 'share', <String, Object?>{'bytes': bytes.length, 'status': result.status.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.backup, 'share failed', error, stackTrace, <String, Object?>{'bytes': bytes.length});
      rethrow;
    }
  }

  /// Null when the user cancels.
  static Future<Uint8List?> pick() async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles();

      if (files.isEmpty) return null;
      final Uint8List bytes = await files.first.xFile.readAsBytes();

      AppLogger.info(LogFlow.backup, 'pick', <String, Object?>{'name': files.first.name, 'bytes': bytes.length});

      return bytes;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.backup, 'pick failed', error, stackTrace);
      rethrow;
    }
  }
}
