import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// Receipts shared to Penny from a bank app, waiting in the inbox (App Group on iOS, the cache on Android); each is handed over once.
abstract final class ShareInbox {
  static const MethodChannel _channel = MethodChannel('penny/inbox');
  static const String textExtension = '.txt';

  /// Paths in the app's temp folder: pictures, or `.txt` for shared text.
  static Future<List<String>> take() async {
    try {
      final List<String> paths = (await _channel.invokeListMethod<String>('take')) ?? const <String>[];

      if (paths.isNotEmpty) AppLogger.info(LogFlow.receipts, 'shareInbox/take', 'shared photos picked up', <String, Object?>{'items': paths.length});

      return paths;
    } on MissingPluginException catch (error, stackTrace) {
      // No native side on this platform yet: nothing was shared.
      AppLogger.warning(LogFlow.receipts, 'shareInbox/unavailable', 'this build has no share inbox', <String, Object?>{'error': '$error', 'stack': '$stackTrace'});

      return const <String>[];
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.receipts, 'shareInbox/take', 'could not pick up the shared photos', error, stackTrace);

      return const <String>[];
    }
  }
}
