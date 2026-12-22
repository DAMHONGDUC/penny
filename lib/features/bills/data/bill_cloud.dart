import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

import '../../../core/logging/app_logger.dart';

/// Where cloud mode keeps bill photos; the device copy stays the one the app shows.
abstract interface class BillCloud {
  /// The account the photos belong to.
  String get owner;

  Future<void> upload(String relativePath, File file);

  /// Writes the cloud copy to [target]; false when the cloud has none.
  Future<bool> download(String relativePath, File target);

  Future<void> delete(String relativePath);
}

/// `users/{uid}/bills/{file name}` in Firebase Storage, guarded by `firebase/storage.rules`.
final class FirebaseBillCloud implements BillCloud {
  FirebaseBillCloud(this._storage, this.uid);

  static const String folder = 'bills';
  static const String contentType = 'image/jpeg';

  final FirebaseStorage _storage;
  final String uid;

  /// Only the file name travels: the device folder is the same on every phone.
  static String pathOf(String uid, String relativePath) => 'users/$uid/$folder/${p.basename(relativePath)}';

  @override
  String get owner => uid;

  Reference _ref(String relativePath) => _storage.ref(pathOf(uid, relativePath));

  @override
  Future<void> upload(String relativePath, File file) async {
    try {
      await _ref(relativePath).putFile(file, SettableMetadata(contentType: contentType));
      AppLogger.info(LogFlow.bills, 'cloudPhoto/upload', 'bill photo uploaded', <String, Object?>{'path': relativePath});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'cloudPhoto/upload', 'could not upload the bill photo', error, stackTrace, <String, Object?>{'path': relativePath});
      rethrow;
    }
  }

  @override
  Future<bool> download(String relativePath, File target) async {
    try {
      await target.parent.create(recursive: true);
      await _ref(relativePath).writeToFile(target);
      AppLogger.info(LogFlow.bills, 'cloudPhoto/download', 'bill photo downloaded', <String, Object?>{'path': relativePath});

      return true;
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'cloudPhoto/download', 'could not download the bill photo', error, stackTrace, <String, Object?>{'path': relativePath, 'code': error.code});
      if (error.code == 'object-not-found') return false;
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'cloudPhoto/download', 'could not download the bill photo', error, stackTrace, <String, Object?>{'path': relativePath});
      rethrow;
    }
  }

  @override
  Future<void> delete(String relativePath) async {
    try {
      await _ref(relativePath).delete();
      AppLogger.info(LogFlow.bills, 'cloudPhoto/delete', 'bill photo deleted from the cloud', <String, Object?>{'path': relativePath});
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'cloudPhoto/delete', 'could not delete the bill photo from the cloud', error, stackTrace, <String, Object?>{'path': relativePath, 'code': error.code});
      if (error.code != 'object-not-found') rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'cloudPhoto/delete', 'could not delete the bill photo from the cloud', error, stackTrace, <String, Object?>{'path': relativePath});
      rethrow;
    }
  }
}
