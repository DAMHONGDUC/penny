import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// A small copy of a photo to send away: upright, JPEG, and without the place, time and phone a camera writes into it.
abstract final class ImageShrink {
  static const int _quality = 80;

  /// Longest side at most [edge]; runs off the UI isolate.
  static Future<Uint8List> toJpeg(Uint8List source, {required int edge}) => compute(_shrink, (source, edge));

  static Uint8List _shrink((Uint8List, int) job) {
    final (Uint8List source, int edge) = job;
    final img.Image? decoded = img.decodeImage(source);

    if (decoded == null) throw const FormatException('not an image');
    final img.Image upright = img.bakeOrientation(decoded);
    final img.Image small = switch (upright) {
      _ when upright.width <= edge && upright.height <= edge => upright,
      _ when upright.width >= upright.height => img.copyResize(upright, width: edge),
      _ => img.copyResize(upright, height: edge),
    };

    return img.encodeJpg(small..exif = img.ExifData(), quality: _quality);
  }
}
