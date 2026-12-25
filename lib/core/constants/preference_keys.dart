/// Keys in shared preferences; device-level choices only, never user data.
final class PreferenceKeys {
  static const String themeMode = 'theme_mode';
  static const String biometricLock = 'biometric_lock';
  static const String savingsTarget = 'savings_target';
  static const String investTarget = 'invest_target';
  static const String savingsRemindOn = 'savings_remind_on';
  static const String savingsRemindMinutes = 'savings_remind_minutes';

  /// The spending log's daily nudges: the master switch, then each part of the day's own switch and time.
  static const String logRemindOn = 'log_remind_on';
  static String logSlotOn(String slot) => 'log_remind_${slot}_on';
  static String logSlotMinutes(String slot) => 'log_remind_${slot}_minutes';
  static const String language = 'language';
  /// The notice sound set picked in Settings; unset means the lightest.
  static const String noticeSound = 'notice_sound';
  static const String statsChart = 'stats_chart';
  static const String demoData = 'demo_data';
  static const String onboarded = 'onboarded';
  static const String osBackup = 'os_backup';

  /// Whether error reports may go to Crashlytics; unset means yes.
  static const String crashReports = 'crash_reports';

  /// Whether sentences and bill photos may go to Gemini; unset means yes.
  static const String aiEnabled = 'ai_enabled';
  static const String billAlbum = 'bill_album';

  /// The source picked first when recording (Sources → a source → Default); unset means the first shown one.
  static const String defaultWallet = 'default_wallet';

  /// The source last picked in a wallet sheet; picked first when recording, ahead of [defaultWallet].
  static const String lastWallet = 'last_wallet';

  /// Debug builds: every QR scan succeeds with a sample code (MockScan), to reach the confirm screen without a real code.
  static const String mockScan = 'mock_scan';

  /// The Apple Pay shortcut has opened Penny at least once.
  static const String applePayReady = 'apple_pay_ready';

  /// sha256 of the bill photos this phone already copied to its "Penny" album (§2.6).
  static const String billAlbumHashes = 'bill_album_hashes';

  /// Cloud mode: this install's id in `users/{uid}/devices`, set when its Secure Enclave key is registered.
  static const String cloudDeviceId = 'cloud_device_id';

  /// Cloud mode: bill photos still to upload for one account (BillUploadQueue).
  static String billUploadQueue(String uid) => 'bill_upload_queue_$uid';

  /// Sync: the cloud revision this device last saw, whether it changed anything since, and when it last synced.
  static const String syncRev = 'sync_rev';
  static const String syncDirty = 'sync_dirty';
  static const String syncAt = 'sync_at';
}
