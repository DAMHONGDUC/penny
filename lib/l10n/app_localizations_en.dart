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
  String get infoButtonLabel => 'Show explanation';

  @override
  String get commonBack => 'Back';

  @override
  String get commonFailed => 'Not done. Try again.';

  @override
  String get currencySuffix => '₫';

  @override
  String get storageLocalTitle => 'Data on this device';

  @override
  String get storageSignInTitle => 'Sign in to sync';

  @override
  String get storageSignInBody =>
      'Your data is kept in your account and opens on your other devices.';

  @override
  String get storageSignInApple => 'Continue with Apple';

  @override
  String get storageSignInGoogle => 'Continue with Google';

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
  String get homeRemaining => 'Left this month';

  @override
  String get homeIncome => 'In';

  @override
  String get homeSpent => 'Out';

  @override
  String get homeSaved => 'Savings';

  @override
  String get homeInvested => 'Investing';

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
  String get addAmountLabel => 'Amount';

  @override
  String get addAmountMissing => 'Enter an amount';

  @override
  String amountMax(String max) {
    return 'Up to $max₫';
  }

  @override
  String get addCategoryMissing => 'Pick a category';

  @override
  String get addNewCategory => 'Add';

  @override
  String get addWallet => 'Payment source';

  @override
  String get addDate => 'Date';

  @override
  String get addToday => 'Today';

  @override
  String get addNote => 'Description';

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
  String get catToneHeader => 'Colour';

  @override
  String catToneLabel(int index) {
    return 'Colour $index';
  }

  @override
  String get catScopeHeader => 'Applies to';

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
  String get statsSpent => 'Spent';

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
  String get settingsStorageBody =>
      'Back up to an encrypted file, kept where you choose';

  @override
  String get settingsBackup => 'Back up';

  @override
  String get settingsRestore => 'Restore';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsDeveloper => 'Developer options';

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
  String get notifyOn => 'Notifications on';

  @override
  String get notifyOff => 'Notifications off';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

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
  String get settingsAccount => 'Account';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'The account and all its cloud data are deleted for good. You sign in once more to confirm.';

  @override
  String get deleteAccountConfirm => 'Delete for good';

  @override
  String get deleteAccountDone => 'Account deleted';

  @override
  String get deleteAccountWrong => 'Sign in with the account you are deleting.';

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

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonShare => 'Share';

  @override
  String get commonDone => 'Done';

  @override
  String get scanTitle => 'Scan QR';

  @override
  String get accountTitle => 'Backup & sync';

  @override
  String get accountSignedOutBody =>
      'Your data always stays on this device. Sign in with Google or Apple to back it up, sync it and use it on another device.';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSignedIn => 'Signed in';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutTitle => 'Sign out of Penny?';

  @override
  String get accountSignOutBody =>
      'Your data stays on this device and in your account.';

  @override
  String get accountSoon => 'Sign-in will work once Penny turns on cloud sync.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String get syncNever => 'Not synced yet';

  @override
  String get syncNeedsUnlock => 'Confirm with Face ID to keep syncing';

  @override
  String get syncFailed => 'The last sync did not finish; Penny will try again';

  @override
  String get syncDone => 'Synced';

  @override
  String get syncOffline => 'Syncing needs a connection';

  @override
  String get syncSignInAgain =>
      'The key on this device no longer works. Sign in again to sync.';

  @override
  String get syncAuto => 'Syncs by itself every 6 hours';

  @override
  String syncLast(String time) {
    return 'Last synced $time';
  }

  @override
  String get scanReceiptNoCamera =>
      'The camera did not open. Turn on camera access in Settings, or choose From photo.';

  @override
  String get scanModeQr => 'QR code';

  @override
  String get scanModeReceipt => 'Receipt';

  @override
  String get scanReceiptHint => 'Fit the whole receipt in the picture';

  @override
  String get scanReceiptShoot => 'Take photo';

  @override
  String get scanHint => 'Fit the payment QR code in the frame';

  @override
  String get scanFromPhoto => 'From photo';

  @override
  String get scanNoCode => 'No QR code in that picture';

  @override
  String get scanCameraDenied =>
      'Penny needs the camera to scan. Turn it on in the phone\'s Settings.';

  @override
  String get qrOneTime =>
      'This code is for one payment only, so it cannot be a fixed expense';

  @override
  String get fixedBillsTitle => 'Recurring';

  @override
  String get fixedBillsEmpty =>
      'Save rent, power or water to pay fast each period';

  @override
  String get fixedBillAdd => 'Add fixed expense';

  @override
  String get fixedBillQr => 'QR code';

  @override
  String get fixedBillRescan => 'Scan again';

  @override
  String get fixedBillNoQr => 'No QR code yet';

  @override
  String get fixedBillScan => 'Scan code';

  @override
  String get fixedBillName => 'Name';

  @override
  String get fixedBillNameHint => 'For example: Rent';

  @override
  String get fixedBillAmountMode => 'Amount';

  @override
  String get amountFixed => 'Fixed';

  @override
  String get amountLast => 'Like last time';

  @override
  String get amountAsk => 'Ask each time';

  @override
  String get fixedBillDeadline => 'Due date';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatQuarterly => 'Quarterly';

  @override
  String get repeatOnce => 'Once';

  @override
  String get repeatNone => 'None';

  @override
  String get fixedBillDueDay => 'Day';

  @override
  String fixedBillDueDayValue(int day) {
    return 'Day $day';
  }

  @override
  String get fixedBillDueDate => 'Due date';

  @override
  String get fixedBillPick => 'Pick';

  @override
  String get fixedBillRemind => 'Reminders';

  @override
  String get remind3Days => '3 days before';

  @override
  String get remind1Day => '1 day before';

  @override
  String get remindDueDay => 'On the day';

  @override
  String get fixedBillNotify => 'Payment reminders';

  @override
  String get fixedBillRemindAt => 'Time';

  @override
  String get fixedBillOverdue => 'Remind each morning when overdue';

  @override
  String get fixedBillOverdueBody => 'Up to 7 days';

  @override
  String get fixedBillDeleteBody =>
      'Transactions already recorded stay as they are.';

  @override
  String get fixedBillAccountChangeTitle => 'Change the receiving account?';

  @override
  String fixedBillAccountChangeBody(String from, String to) {
    return 'From $from to $to. Later payments go to the new account.';
  }

  @override
  String get fixedBillAccountChangeConfirm => 'Change account';

  @override
  String get fixedBillPaidThisPeriod => 'Paid this period';

  @override
  String fixedBillDueIn(String date) {
    return 'Due $date';
  }

  @override
  String get fixedBillSaved => 'Saved';

  @override
  String get confirmTitle => 'Confirm payment';

  @override
  String get confirmTo => 'Pay to';

  @override
  String get confirmPayButton => 'Pay now';

  @override
  String get confirmPayNoBank => 'Save & open bank';

  @override
  String get confirmFixedSwitch => 'Fixed expense';

  @override
  String get confirmRemoveFixedTitle => 'Remove this fixed expense?';

  @override
  String get confirmAmountCopied => 'Amount copied, paste it in the bank app';

  @override
  String get confirmQrInPhotos =>
      'The QR code with the amount is in Photos. In your bank app, choose Scan QR → Photos to fill it in.';

  @override
  String get confirmBankMissing =>
      'Could not open the bank app. Open it yourself and scan the code.';

  @override
  String get pendingHeader => 'Needs confirmation';

  @override
  String pendingQuestion(String amount, String name) {
    return 'Paid $amount to $name?';
  }

  @override
  String get pendingPaid => 'Paid';

  @override
  String get pendingNotThis => 'Not this one';

  @override
  String get pendingConfirmed => 'Payment recorded';

  @override
  String get pendingRemoved => 'Pending payment removed';

  @override
  String get budgetTitle => 'Daily budget';

  @override
  String get budgetAmount => 'Per day';

  @override
  String get budgetCustomHint => 'Other amount';

  @override
  String get budgetAlerts => 'Alerts';

  @override
  String get budgetNotify => 'Daily budget notifications';

  @override
  String get budgetAlert80 => 'At 80%';

  @override
  String get budgetAlertOver => 'At 100%';

  @override
  String get budgetHideAmounts => 'Hide amounts on the lock screen';

  @override
  String get budgetExcluded => 'Left out of the budget';

  @override
  String get budgetOff => 'Delete daily budget';

  @override
  String get budgetHomeToday => 'Today';

  @override
  String get homeGoalSetUp => 'Set a goal';

  @override
  String get budgetNotice80Hidden => '80% of today\'s budget used';

  @override
  String get budgetNoticeOverHidden =>
      'Today\'s budget is reached — open Penny for details';

  @override
  String budgetNotice80(String spent, String limit) {
    return 'Spent $spent of $limit today';
  }

  @override
  String budgetNoticeOver(String spent, String over) {
    return 'Spent $spent, $over over';
  }

  @override
  String budgetNoticeReached(String spent) {
    return 'Spent $spent, today\'s budget is reached';
  }

  @override
  String billNoticeBefore(String name, int days) {
    return '$name is due in $days days';
  }

  @override
  String billNoticeTomorrow(String name) {
    return '$name is due tomorrow';
  }

  @override
  String billNoticeDue(String name) {
    return '$name is due today';
  }

  @override
  String billNoticeOverdue(String name) {
    return '$name is overdue';
  }

  @override
  String get chartDonut => 'Donut';

  @override
  String get chartBars => 'Bars';

  @override
  String get chartDaily => 'Daily';

  @override
  String get chartTrend => 'Trend';

  @override
  String statsVsLastMonthUp(int percent) {
    return '$percent% more than last month';
  }

  @override
  String statsVsLastMonthDown(int percent) {
    return '$percent% less than last month';
  }

  @override
  String get statsVsLastMonthSame => 'Same as last month';

  @override
  String statsDailySummary(int day, String amount) {
    return 'Spending by day, highest on day $day: $amount';
  }

  @override
  String statsTrendSummary(String summary) {
    return 'Last 6 months: $summary';
  }

  @override
  String statsAverage(String amount) {
    return 'Average $amount';
  }

  @override
  String get searchTitle => 'Find transactions';

  @override
  String get searchHint => 'Note or category';

  @override
  String get searchAllWallets => 'All payment sources';

  @override
  String get searchAllCategories => 'All categories';

  @override
  String get searchEmpty => 'No matching transactions';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesHint =>
      'Tap to edit. Tap Edit or hold a category to hide and reorder. Changes apply from this month.';

  @override
  String get categoriesRestore => 'Restore';

  @override
  String get categoriesRestoreBody =>
      'Shows every category again with default names and icons.';

  @override
  String get categoriesHidden => 'Hidden';

  @override
  String get categoriesShow => 'Show';

  @override
  String get categoriesHide => 'Hide';

  @override
  String get detailTitle => 'Details';

  @override
  String get detailBill => 'Bill';

  @override
  String get detailAddPhoto => 'Add photo';

  @override
  String get detailCamera => 'Take photo';

  @override
  String get detailLibrary => 'Choose from library';

  @override
  String get detailReplace => 'Change';

  @override
  String get detailRemovePhoto => 'Remove';

  @override
  String get detailWallet => 'Payment source';

  @override
  String get detailCategory => 'Category';

  @override
  String get detailWhen => 'Time';

  @override
  String get detailStatus => 'Status';

  @override
  String get statusPending => 'Waiting for confirmation';

  @override
  String get statusPaid => 'Paid';

  @override
  String get billsTitle => 'Bills';

  @override
  String get billsEmpty => 'Bill photos you add to transactions show up here';

  @override
  String get photoFailed => 'Photo not saved. Try again.';

  @override
  String get exportTitle => 'Export data';

  @override
  String get exportRange => 'Range';

  @override
  String get rangeThisMonth => 'This month';

  @override
  String get rangeLastMonth => 'Last month';

  @override
  String get rangeThreeMonths => '3 months';

  @override
  String get rangeThisYear => 'This year';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportWarning =>
      'CSV and PDF files are not encrypted; anyone with the file can read it. To move phones, use Back up.';

  @override
  String get exportButton => 'Export';

  @override
  String get exportEmpty => 'No transactions in this range';

  @override
  String get exportDone => 'File created';

  @override
  String get exportReportTitle => 'Spending report';

  @override
  String get exportColumnDate => 'Date';

  @override
  String get exportColumnKind => 'Type';

  @override
  String get exportColumnCategory => 'Category';

  @override
  String get exportColumnAmount => 'Amount';

  @override
  String get exportColumnWallet => 'Payment source';

  @override
  String get exportColumnNote => 'Note';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsManage => 'Manage';

  @override
  String get settingsDemo => 'Sample data';

  @override
  String get settingsDemoBody =>
      'Try Penny with three months of sample transactions. Your real data stays as it is; turn off to go back.';

  @override
  String get homeDemoBanner => 'Showing sample data';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get homeQuickBill => 'Snap a bill';

  @override
  String get homeQuickManual => 'Add';

  @override
  String homePendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments to confirm',
      one: '1 payment to confirm',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentTitle => 'Recent';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homePickMonth => 'Choose a month';

  @override
  String get txList => 'List';

  @override
  String get txBills => 'Bills';

  @override
  String txMonthBills(String month, int count) {
    return '$month · $count bills';
  }

  @override
  String get pendingTitle => 'Needs confirmation';

  @override
  String get pendingShareHint =>
      'Screenshot the receipt in your bank app, then tap Match a receipt';

  @override
  String get settingsLastBackup => 'Last backup';

  @override
  String get settingsLastBackupNever => 'Never backed up';

  @override
  String settingsLastBackupAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'Yesterday',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get budgetDailyMax => 'Amount per day';

  @override
  String amountShortThousand(int n) {
    return '${n}k';
  }

  @override
  String amountShortMillion(int n) {
    return '${n}M';
  }

  @override
  String get budgetExcludedRow => 'Left out';

  @override
  String get budgetExcludedNone => 'None';

  @override
  String budgetLeftToday(String amount) {
    return '$amount left';
  }

  @override
  String budgetOverToday(String amount) {
    return '$amount over';
  }

  @override
  String get exportCsvTitle => 'CSV spreadsheet';

  @override
  String get exportCsvBody => 'Opens in Excel, Google Sheets, Numbers';

  @override
  String get exportPdfTitle => 'PDF report';

  @override
  String get exportPdfBody => 'Total spending and the list of transactions';

  @override
  String get exportBackupTitle => 'Full backup (.penny)';

  @override
  String get exportBackupBody => 'Encrypted with a password, can be restored';

  @override
  String get exportWhereHint => 'Choose where: Files, Google Drive, AirDrop…';

  @override
  String get confirmSuggested => 'Suggested';

  @override
  String get confirmPayFrom => 'Pay from';

  @override
  String get confirmPickCategory => 'Choose a category';

  @override
  String get fixedBillQrRead => 'QR code read';

  @override
  String get fixedBillPerPeriod => 'Each time';

  @override
  String get fixedBillSaveNew => 'Save';

  @override
  String get fixedBillDeleteLink => 'Delete this item';

  @override
  String get detailZoom => 'Enlarge';

  @override
  String get filterTitle => 'Filter transactions';

  @override
  String get filterButton => 'Filter';

  @override
  String filterButtonActive(int count) {
    return 'Filter, $count on';
  }

  @override
  String get filterSort => 'Sort';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortLargest => 'Largest';

  @override
  String get sortSmallest => 'Smallest';

  @override
  String get filterKind => 'Type';

  @override
  String get filterAll => 'All';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterPhoto => 'Bill photo';

  @override
  String get filterWithPhoto => 'With photo';

  @override
  String get filterWithoutPhoto => 'No photo';

  @override
  String get filterAmount => 'Amount';

  @override
  String get filterMin => 'From';

  @override
  String get filterMax => 'To';

  @override
  String get filterDays => 'Days';

  @override
  String get filterWholeMonth => 'Whole month';

  @override
  String get filterCategories => 'Categories';

  @override
  String get filterWallets => 'Payment sources';

  @override
  String get filterReset => 'Reset';

  @override
  String get filterShow => 'Show results';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterNoMatch => 'No transactions match the filter';

  @override
  String filterAmountFrom(String amount) {
    return 'From $amount';
  }

  @override
  String filterAmountTo(String amount) {
    return 'Up to $amount';
  }

  @override
  String filterCountMore(String name, int count) {
    return '$name +$count';
  }

  @override
  String get filterPendingShort => 'Pending';

  @override
  String get detailAmount => 'Amount';

  @override
  String get editCategoryTitle => 'Change category';

  @override
  String get editWalletTitle => 'Change payment source';

  @override
  String get editSaved => 'Changes saved';

  @override
  String get filterBarTitle => 'Filter & sort';

  @override
  String get filterBarNone => 'No filters';

  @override
  String filterBarActive(int count) {
    return '$count on';
  }

  @override
  String get homeQuickFixedBills => 'Recurring';

  @override
  String get homePreviousYear => 'Previous year';

  @override
  String get homeNextYear => 'Next year';

  @override
  String get applePayTitle => 'Log Apple Pay payments';

  @override
  String get applePayIntro =>
      'Set it up once in the Shortcuts app. Then each time you pay with Apple Pay, Penny opens with the amount and the merchant filled in (still editable); you pick the category and save.';

  @override
  String get applePayQuick1 =>
      'Tap Add shortcut, then Add in the Shortcuts app.';

  @override
  String get applePayQuick2 =>
      'Turn on auto-run: Automation tab → + → Transaction → pick your card → Run Immediately → choose the Log to Penny shortcut.';

  @override
  String get applePayOpenShortcuts => 'Open Shortcuts';

  @override
  String get applePaySteps => 'Set up by hand';

  @override
  String get applePayStep1 =>
      'Open Shortcuts, go to the Automation tab, tap +.';

  @override
  String get applePayStep2 =>
      'Choose Transaction, pick your Apple Pay card, choose Run Immediately, then Next.';

  @override
  String get applePayStep3 =>
      'Choose New Blank Automation and add the Open URLs action.';

  @override
  String get applePayStep4 =>
      'Paste the link below as the URL. Replace AMOUNT with the Amount variable and MERCHANT with the Merchant variable.';

  @override
  String get applePayStep5 =>
      'Tap Done. Next time you pay, Penny opens by itself.';

  @override
  String get applePayLink => 'Link to paste';

  @override
  String get applePayCopy => 'Copy link';

  @override
  String get applePayCopied => 'Link copied';

  @override
  String get applePayTry => 'Try it';

  @override
  String get applePayLimits =>
      'Needs iOS 17 or later. Runs only when you tap an Apple Pay card at a till.';

  @override
  String get categoryMore => 'See all';

  @override
  String get categoryAllTitle => 'All categories';

  @override
  String get rangeTitle => 'Pick dates';

  @override
  String get rangePickStart => 'Tap a day, or a last day too for a range';

  @override
  String get rangePickEnd => 'tap a last day for a range';

  @override
  String get rangeLast7 => 'Last 7 days';

  @override
  String get rangeLast30 => 'Last 30 days';

  @override
  String get rangePreviousMonth => 'Previous month';

  @override
  String get rangeNextMonth => 'Next month';

  @override
  String get rangeApply => 'Apply';

  @override
  String get rangeModeDays => 'Days';

  @override
  String get rangeModeMonth => 'Month';

  @override
  String get rangeModeYear => 'Year';

  @override
  String rangeYear(String year) {
    return 'Year $year';
  }

  @override
  String statsVsLastYearUp(int percent) {
    return '$percent% more than last year';
  }

  @override
  String statsVsLastYearDown(int percent) {
    return '$percent% less than last year';
  }

  @override
  String get statsVsLastYearSame => 'Same as last year';

  @override
  String statsVsBeforeUp(int percent) {
    return '$percent% more than the period before';
  }

  @override
  String statsVsBeforeDown(int percent) {
    return '$percent% less than the period before';
  }

  @override
  String get statsVsBeforeSame => 'Same as the period before';

  @override
  String homeRemainingIn(String month) {
    return 'Left in $month';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingRecordTitle => 'Log spending in seconds';

  @override
  String get onboardingRecordBody =>
      'Type it in, snap the bill, or let Apple Pay hand Penny the amount.';

  @override
  String get onboardingQrTitle => 'Scan a QR, pay fast';

  @override
  String get onboardingQrBody =>
      'Scan a payment QR: Penny records the spend and opens your bank app.';

  @override
  String get onboardingInsightTitle => 'See where money goes';

  @override
  String get onboardingInsightBody =>
      'A daily budget, recurring income and expenses with reminders, and charts by day, month or year.';

  @override
  String onboardingPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get settingsOsBackup => 'Include in iPhone backup';

  @override
  String get settingsOsBackupBody =>
      'Off: data stays on this phone and in the .penny files you make.';

  @override
  String get billActionPayNow => 'Pay now';

  @override
  String get billActionPaid => 'Paid';

  @override
  String get fixedBillSaveQr => 'Save QR image';

  @override
  String get fixedBillQrSaved => 'QR image saved to Photos';

  @override
  String get photosDenied =>
      'Penny may not save to Photos. Allow it in iPhone Settings.';

  @override
  String get settingsBillAlbum => 'Save bills to a Penny album';

  @override
  String get settingsBillAlbumBody =>
      'Album photos belong to your library; iCloud Photos may upload them.';

  @override
  String get receiptFromPhoto => 'Match a receipt';

  @override
  String get receiptNoAmount => 'No amount could be read in this picture';

  @override
  String get receiptUsed => 'This receipt was already used';

  @override
  String receiptMatched(String amount) {
    return 'Confirmed $amount with the receipt';
  }

  @override
  String receiptNoMatch(String amount) {
    return 'No pending $amount around the receipt\'s time';
  }

  @override
  String get receiptPickTitle => 'Which payment is this receipt for?';

  @override
  String get paymentMethodsTitle => 'Payment methods';

  @override
  String get homeQuickPayments => 'Payments';

  @override
  String get paymentMethodsIntro =>
      'Each way you pay has a quickest way into Penny.';

  @override
  String get paymentCashTitle => 'Cash';

  @override
  String get paymentCashBody =>
      'Tap Manual entry, type the amount, pick a category and save.';

  @override
  String get paymentQrTitle => 'Payment QR, bank transfer';

  @override
  String get paymentQrBody =>
      'Scan the QR code in Penny: it notes the payment and opens your bank app. Once paid, tap Paid, or share the receipt from your bank app to Penny to confirm it for you.';

  @override
  String get paymentCardTitle => 'Card, paper receipt';

  @override
  String get paymentCardBody =>
      'Take a photo of the receipt, then pick a category; the photo is kept with the transaction.';

  @override
  String get paymentApplePayTitle => 'Apple Pay';

  @override
  String get paymentApplePayBody =>
      'Set it up once in the Shortcuts app: each time you tap your iPhone to pay, Penny opens with the amount and the merchant filled in.';

  @override
  String get paymentApplePayReady =>
      'Penny opens after each tap-to-pay at the counter.';

  @override
  String get paymentNeedsSetup => 'Needs setup';

  @override
  String get paymentReady => 'Ready to use';

  @override
  String get paymentSetUp => 'Set up';

  @override
  String get confirmPayeeBank => 'Bank';

  @override
  String get confirmPayeeAccount => 'Account number';

  @override
  String get confirmPayeeHolder => 'Account holder';

  @override
  String get confirmPayeeNotInCode => 'Not in the code';

  @override
  String get confirmPayeeUnknown => 'Unknown payee';

  @override
  String confirmUnknownBank(String bin) {
    return 'Bank code $bin';
  }

  @override
  String get settingsMockScan => 'Mock QR scan';

  @override
  String get settingsMockScanBody =>
      'Every scan succeeds at once with a sample code, to reach the payment confirm screen. Debug builds only.';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionCamera => 'Camera';

  @override
  String get permissionPhotos => 'Photos';

  @override
  String permissionTitle(String name) {
    return 'Turn on $name for Penny';
  }

  @override
  String get permissionNotificationsWhy =>
      'Penny needs notifications to remind you of recurring income and expense due dates and to tell you when the daily budget is reached. You turned this off, so only Settings can turn it back on.';

  @override
  String get permissionCameraWhy =>
      'Penny needs the camera to scan payment QR codes and photograph receipts. You turned this off, so only Settings can turn it back on.';

  @override
  String get permissionPhotosWhy =>
      'Penny needs Photos to save QR codes and receipt pictures. You turned this off, so only Settings can turn it back on.';

  @override
  String get permissionStepOpen => 'Tap \"Open Settings\" below';

  @override
  String permissionStepPick(String name) {
    return 'Choose $name';
  }

  @override
  String get permissionStepTurnOn => 'Turn it on, then come back to Penny';

  @override
  String get permissionOpenSettings => 'Open Settings';

  @override
  String get permissionLater => 'Later';

  @override
  String get widgetLeftTitle => 'Left this month';

  @override
  String get widgetScan => 'Scan QR';

  @override
  String widgetDaysLeft(int count) {
    return '$count days left';
  }

  @override
  String widgetPerDay(String amount) {
    return '$amount/day';
  }

  @override
  String get widgetWeekTitle => 'Last 7 days';

  @override
  String get widgetDueTitle => 'Coming up';

  @override
  String get widgetNothingDue => 'Nothing due soon';

  @override
  String get fixedBillNeedName => 'It needs a name';

  @override
  String get fixedBillQrOptional => 'Optional. With a code, paying is quicker.';

  @override
  String get fixedBillRemoveQr => 'Remove QR code';

  @override
  String get catSuggestions => 'Suggestions';

  @override
  String get catIconHeader => 'Icon';

  @override
  String get catToneRandom => 'Random';

  @override
  String get savingsTargetLabel => 'Monthly target';

  @override
  String get savingsAmountLabel => 'Amount';

  @override
  String get savingsAdd => 'Record';

  @override
  String get savingsAdded => 'Savings recorded';

  @override
  String get savingsRemind => 'Savings reminder';

  @override
  String get savingsRemindAt => 'Remind at';

  @override
  String get savingsNoTarget => 'Enter a monthly target to track it';

  @override
  String get savingsReached => 'This month\'s target is met';

  @override
  String get savingsHome => 'Savings';

  @override
  String get savingsNotice =>
      'A new month: remember to put money aside for your savings and investing goals';

  @override
  String savingsRemindBody(int days) {
    return 'The first $days days of the month, until the targets are met';
  }

  @override
  String savingsLeft(String amount) {
    return '$amount to go';
  }

  @override
  String savingsOver(String amount) {
    return '$amount past the target';
  }

  @override
  String get savingsRemindTitle => 'Reminder';

  @override
  String get savingsNone => 'Nothing saved this month yet';

  @override
  String savingsGoalCard(int month) {
    return 'Savings in month $month';
  }

  @override
  String investGoalCard(int month) {
    return 'Investing in month $month';
  }

  @override
  String get investNone => 'Nothing invested this month yet';

  @override
  String get investHome => 'Investing';

  @override
  String get investAdd => 'Record';

  @override
  String get savingsSourceLabel => 'Paid from';

  @override
  String get walletsTitle => 'Money sources';

  @override
  String get walletsIntro =>
      'Add a credit card to follow what it owes: spending on it adds to the debt, a card payment takes it off.';

  @override
  String get walletAdd => 'Add source';

  @override
  String get walletAddCard => 'Add card';

  @override
  String get walletAddTitle => 'New money source';

  @override
  String get walletName => 'Name';

  @override
  String get walletNameHint => 'e.g. ZaloPay';

  @override
  String get walletNameHintCredit => 'e.g. Techcombank Visa';

  @override
  String get walletNeedName => 'Give the source a name';

  @override
  String get walletKindStandard => 'Cash / account';

  @override
  String get walletKindCredit => 'Credit card';

  @override
  String get walletOwed => 'Owed';

  @override
  String get walletOwedNow => 'Owed now';

  @override
  String get walletOwedHint => 'From the statement or bank app';

  @override
  String get walletOwedExplain =>
      'Owed = the balance last set + spending on the card − payments onto it. Change the figure above to match the statement.';

  @override
  String get walletUpdateOwed => 'Update';

  @override
  String get walletOwedSaved => 'Balance updated';

  @override
  String get walletSaved => 'Source added';

  @override
  String get walletInUse =>
      'This source has transactions or recurring items, so it can\'t be deleted';

  @override
  String get confirmMarkPaid => 'Paid';

  @override
  String get confirmMarkedPaid => 'Recorded as paid';

  @override
  String get confirmBillAmountHint =>
      'This period\'s amount; change it if this month differs';

  @override
  String get savingsAddCard => 'Record savings';

  @override
  String get investAddCard => 'Record an investment';

  @override
  String get categoriesRename => 'Rename';

  @override
  String get categoriesLook => 'Icon and colour';

  @override
  String get categoriesMoveEarlier => 'Move earlier';

  @override
  String get categoriesMoveLater => 'Move later';

  @override
  String budgetHomeValue(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String get budgetHomeSet => 'Set a daily budget';

  @override
  String budgetHomeLeft(String amount) {
    return 'Daily budget · $amount left';
  }

  @override
  String budgetHomeOver(String amount) {
    return 'Daily budget · $amount over';
  }

  @override
  String get categoriesDone => 'Done';

  @override
  String get categoriesEditHint =>
      'Drag to reorder. Minus hides a category, plus shows it again.';

  @override
  String get categoriesHiddenHeader => 'Hidden';

  @override
  String get walletsReorderHint =>
      'Tap Edit or hold a source to change the order.';

  @override
  String get walletsEditHint =>
      'Drag to change the order. The default source is picked first when logging; with none set, the first source is.';

  @override
  String get walletsDragHandle => 'Drag to reorder';

  @override
  String get walletsCreditHeader => 'Credit';

  @override
  String get fixedIncomeEmpty =>
      'Save a salary or rent you receive to record it fast each period';

  @override
  String get fixedIncomeAdd => 'Add fixed income';

  @override
  String get fixedIncomeDeadline => 'Expected on';

  @override
  String get fixedIncomeNotify => 'Income reminders';

  @override
  String get fixedIncomeReceivedThisPeriod => 'Received this period';

  @override
  String get fixedReceiveInto => 'Receive into';

  @override
  String get fixedMarkSpent => 'Spent';

  @override
  String get fixedMarkReceived => 'Received';

  @override
  String get fixedMarkedSpent => 'Expense recorded';

  @override
  String get fixedMarkedReceived => 'Income recorded';

  @override
  String get fixedRepeat => 'Repeats';

  @override
  String get fixedDue => 'Due';

  @override
  String fixedDueMonthly(int day) {
    return 'Day $day each month';
  }

  @override
  String get fixedRemind => 'Reminders';

  @override
  String get fixedRemindOff => 'Off';

  @override
  String fixedOverdue(String date) {
    return 'Overdue since $date';
  }

  @override
  String get fixedAmountAsk => 'Type this period\'s amount';

  @override
  String get scanFixedExpenses => 'Fixed bills';

  @override
  String get fixedAmountRow => 'Each period';

  @override
  String get fixedRemindWhen => 'Remind';

  @override
  String get transactionTitleHint => 'Title';

  @override
  String get transactionDescHint => 'Description (optional)';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifEmpty => 'No notifications yet';

  @override
  String get notifMarkAll => 'Mark all read';

  @override
  String notifUnreadCount(int count) {
    return '$count unread';
  }

  @override
  String notifSpent(String name) {
    return 'Spent: $name';
  }

  @override
  String notifReceived(String name) {
    return 'Received: $name';
  }

  @override
  String notifPendingNew(String name) {
    return 'Waiting for you to confirm: $name';
  }

  @override
  String notifPendingDone(String name) {
    return 'Confirmed paid: $name';
  }

  @override
  String get fixedDescription => 'Description';

  @override
  String get fixedDescriptionHint => 'Description (optional)';

  @override
  String get transactionTextHeader => 'Title and description';

  @override
  String get transactionInfoHeader => 'Details';

  @override
  String get walletCardHeader => 'Wallet';

  @override
  String get savingsAddAction => 'Add savings';

  @override
  String get investAddAction => 'Add investment';

  @override
  String get fixedBillUnpaid => 'Not paid';

  @override
  String get fixedIncomeUnreceived => 'Not received';

  @override
  String get fixedOverdueStatus => 'Overdue';

  @override
  String get detailTime => 'Time';

  @override
  String get walletsTabAccounts => 'Accounts';

  @override
  String get walletsTabCredit => 'Credit';

  @override
  String get walletsHiddenHeader => 'Hidden';

  @override
  String get walletsHiddenHint =>
      'Hidden sources are left out when picking one; tap the eye to show one again.';

  @override
  String get walletsNoneShown => 'No source is shown.';

  @override
  String get walletsNoCardShown => 'No card is shown.';

  @override
  String get walletShow => 'Show this source';

  @override
  String get walletShownInPickers => 'Show';

  @override
  String get walletHiddenInPickers => 'Hide';

  @override
  String get walletDefault => 'Default';

  @override
  String get walletsDefaultHint =>
      'Turn on Default on a source\'s page to have it picked first when logging.';

  @override
  String get walletsAccountsHeader => 'Cash, wallets & banks';

  @override
  String get cardDetails => 'Details';

  @override
  String get applePayQuickTitle => 'Quick setup';

  @override
  String get applePayLinkTitle => 'Shortcut link';

  @override
  String get statsChartTitle => 'Chart';

  @override
  String get catSuggestCoffee => 'Coffee';

  @override
  String get catSuggestRestaurant => 'Restaurants';

  @override
  String get catSuggestGrocery => 'Groceries';

  @override
  String get catSuggestFuel => 'Fuel';

  @override
  String get catSuggestParking => 'Parking';

  @override
  String get catSuggestTaxi => 'Taxi';

  @override
  String get catSuggestClothes => 'Clothes';

  @override
  String get catSuggestCosmetics => 'Beauty';

  @override
  String get catSuggestHaircut => 'Haircut';

  @override
  String get catSuggestMedicine => 'Medicine';

  @override
  String get catSuggestHospital => 'Doctor visits';

  @override
  String get catSuggestInsurance => 'Insurance';

  @override
  String get catSuggestInternet => 'Internet';

  @override
  String get catSuggestElectric => 'Electricity';

  @override
  String get catSuggestWater => 'Water';

  @override
  String get catSuggestPhone => 'Phone';

  @override
  String get catSuggestRepair => 'Repairs';

  @override
  String get catSuggestFurniture => 'Furniture';

  @override
  String get catSuggestLaundry => 'Laundry';

  @override
  String get catSuggestMovie => 'Movies';

  @override
  String get catSuggestMusic => 'Music';

  @override
  String get catSuggestGame => 'Games';

  @override
  String get catSuggestBook => 'Books';

  @override
  String get catSuggestCourse => 'Courses';

  @override
  String get catSuggestSport => 'Sports';

  @override
  String get catSuggestPets => 'Pets';

  @override
  String get catSuggestKids => 'Children';

  @override
  String get catSuggestCharity => 'Charity';

  @override
  String get catSuggestParty => 'Parties';

  @override
  String get catSuggestSubscription => 'Subscriptions';

  @override
  String get catSuggestHotel => 'Hotels';

  @override
  String get catSuggestBeer => 'Drinks';

  @override
  String get catSuggestTea => 'Milk tea';

  @override
  String get catSuggestTax => 'Tax';

  @override
  String get catSuggestLoan => 'Loan repayment';

  @override
  String get catSuggestInvest => 'Investing';

  @override
  String get catSuggestStock => 'Stocks';

  @override
  String get catSuggestGold => 'Gold';

  @override
  String get catSuggestFlower => 'Flowers';

  @override
  String get catSuggestIncomeInterest => 'Savings interest';

  @override
  String get catSuggestIncomeStock => 'Dividends';

  @override
  String get catSuggestIncomeFreelance => 'Side jobs';

  @override
  String get catSuggestIncomeRent => 'Rental income';

  @override
  String get catSuggestIncomeRefund => 'Refunds';

  @override
  String get catSuggestIncomeAllowance => 'Allowance';

  @override
  String get catSuggestIncomeGifts => 'Gifts received';

  @override
  String get catSuggestIncomeInvest => 'Investing';

  @override
  String get catSuggestIncomeWork => 'Second job';

  @override
  String get seedCategoryFood => 'Food & drink';

  @override
  String get seedCategoryTransport => 'Transport';

  @override
  String get seedCategoryShopping => 'Shopping';

  @override
  String get seedCategoryHousing => 'Housing';

  @override
  String get seedCategoryBills => 'Bills';

  @override
  String get seedCategoryTravel => 'Travel';

  @override
  String get seedCategoryEntertainment => 'Entertainment';

  @override
  String get seedCategoryDating => 'Dating';

  @override
  String get seedCategoryEducation => 'Education';

  @override
  String get seedCategoryGifts => 'Weddings & funerals';

  @override
  String get seedCategoryHealth => 'Health';

  @override
  String get seedCategorySport => 'Sports';

  @override
  String get seedCategorySavings => 'Savings';

  @override
  String get seedCategoryInvest => 'Investing';

  @override
  String get seedCategoryOther => 'Other';

  @override
  String get seedCategorySalary => 'Salary';

  @override
  String get seedCategoryBonus => 'Bonus';

  @override
  String get seedCategorySelling => 'Selling things';

  @override
  String get seedCategoryFreelance => 'Freelance';

  @override
  String get seedCategoryOtherIncome => 'Other';

  @override
  String get seedBillSalary => 'Salary';

  @override
  String get seedBillRent => 'Rent';

  @override
  String get seedBillRentUtilities => 'Rent utilities';

  @override
  String get seedWalletCash => 'Cash';

  @override
  String get seedWalletMomoLater => 'MoMo Pay Later';

  @override
  String get demoPho => 'Beef pho';

  @override
  String get demoLunch => 'Lunch';

  @override
  String get demoCoffee => 'Coffee';

  @override
  String get demoFuel => 'Fuel';

  @override
  String get demoSupermarket => 'Supermarket';

  @override
  String get demoMovie => 'Movies';

  @override
  String get demoPharmacy => 'Pharmacy';

  @override
  String get demoRent => 'Rent';

  @override
  String get demoPower => 'Electricity';

  @override
  String get applePaySampleMerchant => 'Supermarket';

  @override
  String get fixedTotalsTitle => 'Each period';

  @override
  String get fixedTotalIncome => 'Fixed income';

  @override
  String get fixedTotalExpense => 'Fixed expenses';

  @override
  String get fixedTotalAvailable => 'Available';

  @override
  String get fixedTotalsNote => 'Items asked each time are left out';

  @override
  String get detailPlatform => 'Platform';

  @override
  String get platformNone => 'None';

  @override
  String get seedCategoryAi => 'AI';

  @override
  String get seedCategoryCoffee => 'Coffee';

  @override
  String get seedCategoryBeauty => 'Beauty';

  @override
  String get seedCategoryPets => 'Pets';

  @override
  String get seedCategoryKids => 'Kids';

  @override
  String get applePaySetup => 'Set it up';

  @override
  String get applePaySetupCopied =>
      'Link copied. In Shortcuts: Automation → + → Transaction → Open URL → paste.';

  @override
  String get fixedUndoPaid => 'Undo';

  @override
  String get fixedUndonePaid => 'Undone: not paid this period';

  @override
  String get fixedUndoneReceived => 'Undone: not received this period';

  @override
  String get fixedExpenseListTitle => 'Fixed expenses';

  @override
  String get fixedIncomeListTitle => 'Fixed income';

  @override
  String get fixedReorderHint =>
      'Tap Edit or hold an item to change the order.';

  @override
  String get fixedReorderEditHint =>
      'Drag to change the order. New items go to the end.';
}
