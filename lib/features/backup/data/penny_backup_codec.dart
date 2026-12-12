import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../../core/logging/app_logger.dart';
import '../domain/backup_service.dart';

/// `.penny` file layout: magic · version · salt · nonce · mac · AES-256-GCM ciphertext of JSON.
/// The key comes from the user's password through Argon2id; nothing about it is stored.
final class PennyBackupCodec {
  static const List<int> magic = <int>[0x50, 0x45, 0x4E, 0x4E, 0x59]; // "PENNY"
  static const int version = 1;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int macLength = 16;
  static const int headerLength = 5 + 1 + saltLength + nonceLength + macLength;

  static final AesGcm _cipher = AesGcm.with256bits();
  static final Random _random = Random.secure();

  /// OWASP's Argon2id floor: 19 MiB, 2 passes, 1 lane.
  static final Argon2id _kdf = Argon2id(parallelism: 1, memory: 19456, iterations: 2, hashLength: 32);

  static Future<Uint8List> encode(Map<String, Object?> payload, String password) async {
    final List<int> salt = List<int>.generate(saltLength, (int _) => _random.nextInt(256));
    final SecretKey key = await _kdf.deriveKeyFromPassword(password: password, nonce: salt);
    final List<int> clear = utf8.encode(jsonEncode(payload));
    final SecretBox box = await _cipher.encrypt(clear, secretKey: key);
    final BytesBuilder out = BytesBuilder(copy: false)
      ..add(magic)
      ..addByte(version)
      ..add(salt)
      ..add(box.nonce)
      ..add(box.mac.bytes)
      ..add(box.cipherText);

    return out.toBytes();
  }

  static Future<Map<String, Object?>> decode(Uint8List bytes, String password) async {
    if (bytes.length < headerLength || !_startsWithMagic(bytes)) throw const BackupInvalidFile('not a .penny file');
    if (bytes[5] != version) throw BackupInvalidFile('unsupported version ${bytes[5]}');

    int offset = 6;
    final List<int> salt = bytes.sublist(offset, offset += saltLength);
    final List<int> nonce = bytes.sublist(offset, offset += nonceLength);
    final List<int> mac = bytes.sublist(offset, offset += macLength);
    final List<int> cipherText = bytes.sublist(offset);
    final SecretKey key = await _kdf.deriveKeyFromPassword(password: password, nonce: salt);
    final List<int> clear;

    try {
      clear = await _cipher.decrypt(SecretBox(cipherText, nonce: nonce, mac: Mac(mac)), secretKey: key);
    } on SecretBoxAuthenticationError catch (error) {
      // A wrong password and a tampered file look the same to GCM; the password is far likelier.
      AppLogger.warning(LogFlow.backup, 'backup did not open', <String, Object?>{'error': error.toString(), 'bytes': bytes.length});
      throw const BackupWrongPassword();
    }
    final Object? decoded = jsonDecode(utf8.decode(clear));

    if (decoded is! Map<String, Object?>) throw const BackupInvalidFile('payload is not an object');

    return decoded;
  }

  static bool _startsWithMagic(Uint8List bytes) {
    for (int i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) return false;
    }

    return true;
  }
}
