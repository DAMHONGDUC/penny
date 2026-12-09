import 'dart:typed_data';

/// Encrypted full backups (`.penny`, PLAN.md §2.3).
abstract interface class BackupService {
  /// Every table, encrypted with a key derived from [password].
  Future<Uint8List> export(String password);

  /// Replaces all data with the backup's; returns how many transactions it held.
  Future<int> restore(Uint8List bytes, String password);
}

/// The file is not a Penny backup, or it is damaged.
final class BackupInvalidFile implements Exception {
  const BackupInvalidFile(this.reason);

  final String reason;

  @override
  String toString() => 'BackupInvalidFile($reason)';
}

/// The password does not open this backup.
final class BackupWrongPassword implements Exception {
  const BackupWrongPassword();

  @override
  String toString() => 'BackupWrongPassword';
}
