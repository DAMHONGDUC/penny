import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/logging/app_logger.dart';
import 'bill_cloud.dart';
import 'bill_upload_queue.dart';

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

/// Compresses bill photos into `documents/bills/`; in cloud mode [cloud] keeps a copy for the user's other phones.
/// A failed upload waits in [queue] until [retryPending] sends it.
final class BillPhotoStore {
  BillPhotoStore({Future<Directory> Function()? root, this.cloud, this.queue}) : _root = root ?? getApplicationDocumentsDirectory;

  static const String folder = 'bills';
  static const int photoEdge = 1600;
  static const int thumbEdge = 320;
  static const int photoQuality = 80;
  static const int thumbQuality = 70;

  final Future<Directory> Function() _root;
  final BillCloud? cloud;
  final BillUploadQueue? queue;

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
      AppLogger.info(LogFlow.bills, 'photo/export', 'bill photo saved in the app', <String, Object?>{
        'transaction': transactionId,
        'sourceBytes': source.length,
        'photoBytes': files.photo.length,
        'thumbBytes': files.thumb.length,
      });
      // Not awaited, like every cloud write: the photo shows from the device while offline.
      unawaited(upload(<String>[paths.photoPath, paths.thumbPath]));

      return paths;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'photo/export', 'could not save the bill photo in the app', error, stackTrace, <String, Object?>{'transaction': transactionId, 'bytes': source.length});
      rethrow;
    }
  }

  Future<File> resolve(String relativePath) async => File(p.join((await _root()).path, relativePath));

  /// The device file, fetched from [cloud] first when this phone does not have it.
  Future<File> fetch(String relativePath) async {
    final File file = await resolve(relativePath);
    final BillCloud? remote = cloud;

    if (remote == null || await file.exists()) return file;
    try {
      await remote.download(relativePath, file);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'cloudPhoto/fetch', 'could not fetch the bill photo to show it', error, stackTrace, <String, Object?>{'path': relativePath});
    }

    return file;
  }

  /// Copies the device files to [to] (or [cloud]); returns how many landed. A failed file waits in
  /// [queue]; one that landed, or is gone from the device, leaves it.
  Future<int> upload(List<String?> relativePaths, {BillCloud? to}) async {
    final BillCloud? remote = to ?? cloud;
    int landed = 0;

    if (remote == null) return landed;
    for (final String? path in relativePaths) {
      if (path == null) continue;
      try {
        final File file = await resolve(path);

        if (await file.exists()) {
          await remote.upload(path, file);
          landed++;
        }
        await queue?.remove(remote.owner, path);
      } catch (error, stackTrace) {
        AppLogger.error(LogFlow.bills, 'cloudPhoto/upload', 'could not upload the bill photo', error, stackTrace, <String, Object?>{'path': path});
        await queue?.add(remote.owner, path);
      }
    }

    return landed;
  }

  /// Sends what earlier uploads left in [queue]; called when the app opens, comes back or unlocks.
  Future<int> retryPending() async {
    final BillCloud? remote = cloud;
    final List<String> pending = remote == null ? <String>[] : queue?.pending(remote.owner) ?? <String>[];

    if (pending.isEmpty) return 0;
    final int landed = await upload(pending);

    AppLogger.info(LogFlow.bills, 'uploadQueue/retry', 'waiting bill photos uploaded again', <String, Object?>{'pending': pending.length, 'landed': landed});

    return landed;
  }

  /// Fetches every file this phone lacks from [from]; returns how many arrived.
  Future<int> downloadMissing(List<String?> relativePaths, {required BillCloud from}) async {
    int arrived = 0;

    for (final String? path in relativePaths) {
      if (path == null) continue;
      try {
        final File file = await resolve(path);

        if (await file.exists()) continue;
        if (await from.download(path, file)) arrived++;
      } catch (error, stackTrace) {
        AppLogger.error(LogFlow.bills, 'cloudPhoto/download', 'could not download the bill photo', error, stackTrace, <String, Object?>{'path': path});
      }
    }

    return arrived;
  }

  /// Penny's copies only, on the device and in [cloud]; a copy in the phone's photo library belongs to the user.
  Future<void> delete(List<String?> relativePaths) async {
    final BillCloud? remote = cloud;

    for (final String? path in relativePaths) {
      if (path == null) continue;
      try {
        final File file = await resolve(path);

        if (await file.exists()) await file.delete();
      } catch (error, stackTrace) {
        AppLogger.error(LogFlow.bills, 'photo/delete', 'could not delete the bill photo', error, stackTrace, <String, Object?>{'path': path});
      }
      if (remote == null) continue;
      await queue?.remove(remote.owner, path);
      // BillCloud.delete logs its own failure.
      unawaited(remote.delete(path).catchError((Object _) {}));
    }
  }
}
