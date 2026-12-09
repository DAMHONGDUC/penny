import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/logging/app_logger.dart';

/// The two files kept per bill (PLAN.md §2.6 step 2).
final class BillPhotoFiles {
  const BillPhotoFiles({required this.photo, required this.thumb});

  final Uint8List photo;
  final Uint8List thumb;
}

/// Saved paths, relative to the documents folder so they survive app container moves on iOS.
final class BillPhotoPaths {
  const BillPhotoPaths({required this.photoPath, required this.thumbPath});

  final String photoPath;
  final String thumbPath;
}

/// Compresses bill photos and keeps them in `documents/bills/`.
final class BillPhotoStore {
  BillPhotoStore({Future<Directory> Function()? root}) : _root = root ?? getApplicationDocumentsDirectory;

  static const String folder = 'bills';
  static const int photoEdge = 1600;
  static const int thumbEdge = 320;
  static const int photoQuality = 80;
  static const int thumbQuality = 70;

  final Future<Directory> Function() _root;

  /// Longest edge to [photoEdge] and [thumbEdge], JPEG; runs off the UI isolate.
  static Future<BillPhotoFiles> compress(Uint8List source) => compute(_compress, source);

  static BillPhotoFiles _compress(Uint8List source) {
    final img.Image? decoded = img.decodeImage(source);

    if (decoded == null) throw const FormatException('not an image');
    final img.Image upright = img.bakeOrientation(decoded);

    return BillPhotoFiles(
      photo: img.encodeJpg(_fit(upright, photoEdge), quality: photoQuality),
      thumb: img.encodeJpg(_fit(upright, thumbEdge), quality: thumbQuality),
    );
  }

  static img.Image _fit(img.Image image, int edge) {
    if (image.width <= edge && image.height <= edge) return image;

    return image.width >= image.height ? img.copyResize(image, width: edge) : img.copyResize(image, height: edge);
  }

  Future<BillPhotoPaths> save(String transactionId, Uint8List source) async {
    try {
      final BillPhotoFiles files = await compress(source);
      final Directory root = await _root();
      final Directory bills = Directory(p.join(root.path, folder));
      final String stamp = DateTime.now().millisecondsSinceEpoch.toString();
      final BillPhotoPaths paths = BillPhotoPaths(
        photoPath: p.join(folder, '${transactionId}_$stamp.jpg'),
        thumbPath: p.join(folder, '${transactionId}_${stamp}_thumb.jpg'),
      );

      await bills.create(recursive: true);
      await File(p.join(root.path, paths.photoPath)).writeAsBytes(files.photo, flush: true);
      await File(p.join(root.path, paths.thumbPath)).writeAsBytes(files.thumb, flush: true);
      AppLogger.info(LogFlow.bills, 'save photo', <String, Object?>{
        'transaction': transactionId,
        'sourceBytes': source.length,
        'photoBytes': files.photo.length,
        'thumbBytes': files.thumb.length,
      });

      return paths;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'save photo failed', error, stackTrace, <String, Object?>{'transaction': transactionId, 'bytes': source.length});
      rethrow;
    }
  }

  Future<File> resolve(String relativePath) async => File(p.join((await _root()).path, relativePath));

  /// Penny's copies only; a copy in the phone's photo library belongs to the user.
  Future<void> delete(List<String?> relativePaths) async {
    for (final String? path in relativePaths) {
      if (path == null) continue;
      try {
        final File file = await resolve(path);

        if (await file.exists()) await file.delete();
      } catch (error, stackTrace) {
        AppLogger.error(LogFlow.bills, 'delete photo failed', error, stackTrace, <String, Object?>{'path': path});
      }
    }
  }
}
