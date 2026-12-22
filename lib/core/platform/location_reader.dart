import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// A position, and the name of the place there when the phone could find one.
typedef LocationFix = ({double latitude, double longitude, String? name});

/// Reads the phone's position once, through a `penny/location` channel; no SDK is added.
/// The position is never logged, only whether it came with a name.
abstract final class LocationReader {
  static const MethodChannel _channel = MethodChannel('penny/location');

  /// Longer than the platforms' own limits, so a lost answer never leaves the caller waiting.
  static const Duration _timeout = Duration(seconds: 30);

  /// [language] is the language the place is named in.
  static Future<LocationFix> current({required String language}) async {
    try {
      final Map<String, Object?>? found = await _channel.invokeMapMethod<String, Object?>('current', language).timeout(_timeout);
      final String? name = found?['name'] as String?;
      final LocationFix fix = (latitude: found!['latitude']! as double, longitude: found['longitude']! as double, name: name);

      AppLogger.info(LogFlow.transactions, 'place/read', 'current place read', <String, Object?>{'named': name != null});

      return fix;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'place/read', 'could not read the current place', error, stackTrace);
      rethrow;
    }
  }
}
