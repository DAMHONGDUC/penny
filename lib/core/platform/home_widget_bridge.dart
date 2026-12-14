import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// Hands the home screen widget its numbers, formatted already; the native side keeps them in the App Group
/// and reloads the widget. Values must not be null: the App Group cannot store one.
abstract final class HomeWidgetBridge {
  static const MethodChannel _channel = MethodChannel('penny/widget');

  static Future<void> update(Map<String, Object> values) async {
    try {
      await _channel.invokeMethod<void>('update', values);
    } on MissingPluginException {
      // No widget on this platform (Android, tests): nothing to update.
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, 'home widget update failed', error, stackTrace, <String, Object?>{'keys': values.keys.toList()});
    }
  }
}
