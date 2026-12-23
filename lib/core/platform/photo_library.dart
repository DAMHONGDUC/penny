import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// Where a saved picture ended up.
enum PhotoSaveResult {
  /// In the "Penny" album.
  album,

  /// In Recents only: add-only access, or the album could not be made.
  recents,

  /// The user refused access.
  denied,
}

/// Saves pictures to the photo library through the small `penny/photos` channel (PLAN.md §2.6); on Android, always the "Penny" folder of the gallery.
abstract final class PhotoLibrary {
  static const MethodChannel _channel = MethodChannel('penny/photos');

  /// [album] asks for read-write access and files it under "Penny"; without it, add-only access to Recents.
  static Future<PhotoSaveResult> save(Uint8List bytes, {required bool album, DateTime? takenAt}) async {
    try {
      final String? result = await _channel.invokeMethod<String>('save', <String, Object?>{
        'bytes': bytes,
        'album': album,
        'takenAt': takenAt?.millisecondsSinceEpoch,
      });
      final PhotoSaveResult saved = PhotoSaveResult.values.asNameMap()[result] ?? PhotoSaveResult.denied;

      AppLogger.info(LogFlow.bills, 'photo/save', 'phone album answered the save', <String, Object?>{'album': album, 'result': saved.name, 'bytes': bytes.length});

      return saved;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'photo/save', 'could not save the photo to the phone album', error, stackTrace, <String, Object?>{'album': album, 'bytes': bytes.length});
      rethrow;
    }
  }
}
