import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// On-device text recognition (Apple Vision through a channel); iOS only for now.
abstract final class TextReader {
  static const MethodChannel _channel = MethodChannel('penny/text');

  /// The picture's text lines, top to bottom.
  static Future<List<String>> read(String imagePath) => _read('read', imagePath);

  /// One line per printed row, so a price stands beside its name, as on a shop bill.
  static Future<List<String>> readRows(String imagePath) => _read('readRows', imagePath);

  static Future<List<String>> _read(String method, String imagePath) async {
    try {
      final List<String> lines = (await _channel.invokeListMethod<String>(method, imagePath)) ?? const <String>[];

      AppLogger.info(LogFlow.receipts, 'text/read', 'text read from the photo', <String, Object?>{'lines': lines.length});

      return lines;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.receipts, 'text/read', 'could not read text from the photo', error, stackTrace);
      rethrow;
    }
  }
}
