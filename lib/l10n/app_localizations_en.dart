// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Penny';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonFailed => 'Not done. Try again.';

  @override
  String get currencySuffix => '₫';

  @override
  String get storageTitle => 'Where should your data live?';

  @override
  String get storageSubtitle => 'You can change this later in Settings.';

  @override
  String get storageLocalTitle => 'Only on this device';

  @override
  String get storageLocalBody =>
      'No account needed. Data never leaves the phone; back up from time to time.';

  @override
  String get storageCloudTitle => 'Sync to the cloud';

  @override
  String get storageCloudBody =>
      'Sign in with Google or Apple and use several devices.';

  @override
  String get storageCloudSoon => 'Coming soon';

  @override
  String get storageContinue => 'Continue';

  @override
  String get lockTitle => 'Your ledger\nis locked';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockReason => 'Unlock Penny';

  @override
  String get lockFailed => 'Not unlocked. Try again.';

  @override
  String homeMonth(int month) {
    return 'Month $month';
  }

  @override
  String get homePreviousMonth => 'Previous month';

  @override
  String get homeNextMonth => 'Next month';

  @override
  String get homeRemaining => 'LEFT THIS MONTH';

  @override
  String get homeIncome => 'In';

  @override
  String get homeSpent => 'Out';

  @override
  String get homeSaved => 'Saved';

  @override
  String get homeCard => 'Card bill';

  @override
  String get homeRecent => 'Transactions';

  @override
  String get homeEmptyTitle => 'No transactions yet';

  @override
  String get homeEmptyBody => 'Tap + to record the first one this month.';

  @override
  String get homeDeleted => 'Transaction deleted';

  @override
  String get navHome => 'Overview';

  @override
  String get navAdd => 'Add transaction';

  @override
  String get navStats => 'Statistics';

  @override
  String get navSettings => 'Settings';

  @override
  String get addExpense => 'Expense';

  @override
  String get addIncome => 'Income';

  @override
  String get addAmountLabel => 'AMOUNT';

  @override
  String get addAmountMissing => 'Enter an amount';

  @override
  String get addCategoryMissing => 'Pick a category';

  @override
  String get addNewCategory => 'Add';

  @override
  String get addWallet => 'Wallet';

  @override
  String get addDate => 'Date';

  @override
  String get addToday => 'Today';

  @override
  String get addNote => 'Note';

  @override
  String get addNoteHint => 'Optional';

  @override
  String get addSave => 'Save';

  @override
  String get addSaveFailed => 'Not saved. Try again.';

  @override
  String get catTitle => 'Add category';

  @override
  String get catNameLabel => 'Category name';

  @override
  String get catNameHint => 'For example: Travel';

  @override
  String get catNameMissing => 'Enter a name';

  @override
  String catIconLabel(int index) {
    return 'Icon $index';
  }

  @override
  String get catScopeHeader => 'APPLIES TO';

  @override
  String get catScopeLater => 'This month and later';

  @override
  String get catScopeLaterBody => 'New months keep this category';

  @override
  String get catScopeDefault => 'Default';

  @override
  String catScopeOnly(int month) {
    return 'Only month $month';
  }

  @override
  String get catScopeOnlyBody => 'Gone next month';

  @override
  String get catBudget => 'Counts toward the daily budget';

  @override
  String get catBudgetBody => 'Turn off for large, rare costs';

  @override
  String get catAdd => 'Add category';

  @override
  String get catAddFailed => 'Not added. Try again.';

  @override
  String get statsSpent => 'SPENT';

  @override
  String get statsEmpty => 'No spending this month yet';

  @override
  String statsChartSummary(String summary) {
    return 'Spending by category: $summary';
  }

  @override
  String statsPercent(int percent) {
    return '$percent%';
  }

  @override
  String get settingsStorageBody => 'Not synced to the cloud';

  @override
  String get settingsBackup => 'Back up';

  @override
  String get settingsRestore => 'Restore';

  @override
  String get settingsSecurity => 'SECURITY';

  @override
  String get settingsBiometric => 'Face ID / fingerprint';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDeleteAll => 'Delete all data on this device';

  @override
  String get deleteAllTitle => 'Delete all data?';

  @override
  String get deleteAllBody =>
      'Every transaction on this device will be gone for good unless you have a backup.';

  @override
  String get deleteAllConfirm => 'Delete all';

  @override
  String get deleteAllDone => 'All data deleted';

  @override
  String get backupPasswordTitle => 'Set a backup password';

  @override
  String get backupPasswordBody =>
      'You need it to restore. Penny does not keep it and cannot recover it.';

  @override
  String get backupPasswordHint => 'Password (8 characters or more)';

  @override
  String get backupPasswordShort => 'At least 8 characters';

  @override
  String get backupExport => 'Create backup';

  @override
  String get restorePasswordTitle => 'Enter the backup password';

  @override
  String get restoreWarning =>
      'The data on this device will be replaced by the backup.';

  @override
  String get backupDone => 'Backup created';

  @override
  String restoreDone(int count) {
    return 'Restored $count transactions';
  }

  @override
  String get backupWrongPassword => 'Wrong password';

  @override
  String get backupInvalid => 'This file is not a Penny backup';

  @override
  String get backupFailed => 'Not done. Try again.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';
}
