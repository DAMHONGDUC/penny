import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/preference_keys.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/platform/photo_library.dart';

/// Copies bill photos to this phone's "Penny" album once each (PLAN.md §2.6): the sha256 of every
/// picture already added is kept on the device, so re-attaching the same image adds nothing.
final class BillAlbum {
  const BillAlbum(this._preferences, {this._save});

  /// The newest hashes kept; an older picture added again is at worst a second copy.
  static const int keep = 2000;

  final SharedPreferences _preferences;
  final Future<PhotoSaveResult> Function(Uint8List bytes, DateTime takenAt)? _save;

  /// Null when the picture was already in the library.
  Future<PhotoSaveResult?> addOnce(Uint8List bytes, DateTime takenAt) async {
    final String hash = await sha256Of(bytes);
    final List<String> added = _preferences.getStringList(PreferenceKeys.billAlbumHashes) ?? <String>[];

    if (added.contains(hash)) {
      AppLogger.info(LogFlow.bills, 'album/copySkipped', 'photo is already in the album, not copied again', <String, Object?>{'hash': hash});

      return null;
    }
    final PhotoSaveResult result = await (_save ?? _photos)(bytes, takenAt);

    if (result != PhotoSaveResult.denied) {
      final List<String> next = <String>[...added, hash];

      await _preferences.setStringList(PreferenceKeys.billAlbumHashes, next.skip(next.length > keep ? next.length - keep : 0).toList());
    }
    AppLogger.info(LogFlow.bills, 'album/copy', 'album answered the copy of the bill photo', <String, Object?>{'hash': hash, 'result': result.name});

    return result;
  }

  static Future<PhotoSaveResult> _photos(Uint8List bytes, DateTime takenAt) => PhotoLibrary.save(bytes, album: true, takenAt: takenAt);

  static Future<String> sha256Of(Uint8List bytes) async {
    final Hash hash = await Sha256().hash(bytes);

    return hash.bytes.map((int byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}
