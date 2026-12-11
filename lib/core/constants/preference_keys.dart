/// Keys in shared preferences; device-level choices only, never user data.
final class PreferenceKeys {
  static const String storageMode = 'storage_mode';
  static const String themeMode = 'theme_mode';
  static const String biometricLock = 'biometric_lock';
  static const String language = 'language';
  static const String statsChart = 'stats_chart';
  static const String demoData = 'demo_data';
  static const String lastBackupAt = 'last_backup_at';
  static const String onboarded = 'onboarded';
  static const String osBackup = 'os_backup';
  static const String billAlbum = 'bill_album';

  /// Cloud mode: this install's id in `users/{uid}/devices`, set when its Secure Enclave key is registered.
  static const String cloudDeviceId = 'cloud_device_id';
}
