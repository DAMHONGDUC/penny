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
  String get storageSignInTitle => 'Sign in to sync';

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
      'Every transaction and the quick note chat on this device will be gone for good unless you have synced them to the cloud.';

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
      'The account, all its cloud data and the quick note chat are deleted for good. You sign in once more to confirm.';

  @override
  String get deleteAccountConfirm => 'Delete for good';

  @override
  String get deleteAccountDone => 'Account deleted';

  @override
  String get deleteAccountWrong => 'Sign in with the account you are deleting.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNoticeSound => 'Notice sound';

  @override
  String get noticeSoundAir => 'Soft';

  @override
  String get noticeSoundDrop => 'Drop';

  @override
  String get noticeSoundChime => 'Chime';

  @override
  String get noticeSoundOff => 'Off';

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
  String get accountTitle => 'Cloud sync';

  @override
  String get accountSignedOutBody =>
      'Your data always stays on this device. Sign in with Google or Apple to sync it to the cloud and use it on another device.';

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
  String get scanCameraFailed =>
      'The camera did not open. You can pick a QR code from a photo instead.';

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
  String budgetNoticeUsedHidden(int percent) {
    return '$percent% of today\'s budget used';
  }

  @override
  String get budgetNoticeOverHidden =>
      'Today\'s budget is reached — open Penny for details';

  @override
  String budgetNoticeUsed(String spent, String limit) {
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
      'Tap to edit, hide, or move between Main and Secondary. Hold a category, then drag to reorder. Changes apply from this month.';

  @override
  String get categoriesRestore => 'Restore';

  @override
  String get categoriesRestoreBody =>
      'Shows every category again and gives back the default names, icons and sections.';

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
      'CSV and PDF files are not encrypted; anyone with the file can read it. To move phones, sign in and sync.';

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
  String filterButtonCount(int count) {
    return 'Filter · $count';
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
  String get applePaySteps => 'Steps';

  @override
  String get applePayStep1 =>
      'Tap Create below, then choose Transaction (iOS 26: Wallet).';

  @override
  String get applePayStep2 =>
      'Pick your Apple Pay card, choose Run Immediately, then tap Next.';

  @override
  String get applePayStep3 =>
      'Choose New Blank Automation (iOS 26: Create New Shortcut), tap Add Action, search for Penny, choose Ghi vào Penny.';

  @override
  String get applePayStep4 =>
      'Tap the Số tiền field, choose Shortcut Input, tap it again and choose Amount. Do the same for the Nơi mua field and choose Merchant.';

  @override
  String get applePayStep5 =>
      'Tap Done. Next time you pay, Penny opens by itself.';

  @override
  String get applePayTry => 'Try it';

  @override
  String get applePayLimits =>
      'Needs iOS 17 or later. Runs only when you tap an Apple Pay card at a till. iOS lets no app install an automation, so you create it once by following the steps.';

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
  String get rangeStartMissing => 'Pick at least one day';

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
      'Type it in, or let Apple Pay hand Penny the amount.';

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
  String get settingsCrashReports => 'Send error reports';

  @override
  String get settingsCrashReportsInfo =>
      'On (default): when Penny hits an error, the phone sends a report to Google\'s Firebase Crashlytics to find the cause. It holds what failed and at which step, the steps just before it, the phone model and the app version.\n\nPenny sends no amounts, notes, payees or bill photos.\n\nOff: nothing is sent, and reports still waiting on the phone are deleted.';

  @override
  String get screenErrorTitle => 'This part could not open';

  @override
  String get screenErrorBody =>
      'Penny hit an error while showing the screen. Try again.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get settingsOsBackup => 'Include in iPhone backup';

  @override
  String get settingsOsBackupInfo =>
      'On: whenever the iPhone backs itself up (iCloud Backup in iOS Settings, or a backup to a computer), Penny\'s data goes with it. Penny uploads nothing itself.\n\nGetting it back: only by restoring the whole iPhone, for example when setting up a new phone from that backup.\n\nNot the same as sync: sync needs sign-in, runs every 6 hours and works across devices.\n\nOff (default): data stays on this phone, and in the cloud if you sync.';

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
  String get settingsBillAlbumInfo =>
      'On: every bill photo you take or pick is also copied to a \"Penny\" album in the Photos app. Needs access to Photos.\n\nAlbum photos belong to your library: with iCloud Photos on, iOS may upload them, and deleting a transaction leaves the album copy.\n\nOff (default): bill photos stay inside Penny, and in the cloud if you sync.';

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
      'Penny needs the camera to scan payment QR codes. You turned this off, so only Settings can turn it back on.';

  @override
  String get permissionPhotosWhy =>
      'Penny needs Photos to save QR codes. You turned this off, so only Settings can turn it back on.';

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
  String get catColorCustom => 'Custom colour';

  @override
  String get catColorHex => 'ARGB code';

  @override
  String get catColorHexInvalid => 'Enter 8 ARGB digits or 6 RGB digits';

  @override
  String get catColorAlpha => 'A · Opacity';

  @override
  String get catColorRed => 'R · Red';

  @override
  String get catColorGreen => 'G · Green';

  @override
  String get catColorBlue => 'B · Blue';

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
  String get categoriesHiddenHeader => 'Hidden';

  @override
  String get walletsReorderHint =>
      'Hold a source, then drag to change the order.';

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
  String get notifUnread => 'Unread';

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
  String get statsChartTitle => 'Chart';

  @override
  String get seedCategoryRestaurant => 'Restaurants';

  @override
  String get seedCategoryGrocery => 'Groceries';

  @override
  String get seedCategoryDelivery => 'Food delivery';

  @override
  String get seedCategorySnack => 'Snacks';

  @override
  String get seedCategoryTea => 'Milk tea';

  @override
  String get seedCategoryBeer => 'Drinks';

  @override
  String get seedCategoryFuel => 'Fuel';

  @override
  String get seedCategoryParking => 'Parking';

  @override
  String get seedCategoryTaxi => 'Taxi';

  @override
  String get seedCategoryBus => 'Bus';

  @override
  String get seedCategoryCarCare => 'Vehicle care';

  @override
  String get seedCategoryToll => 'Road tolls';

  @override
  String get seedCategoryClothes => 'Clothes';

  @override
  String get seedCategoryCosmetics => 'Cosmetics';

  @override
  String get seedCategoryHaircut => 'Haircut';

  @override
  String get seedCategoryElectronics => 'Electronics';

  @override
  String get seedCategoryFurniture => 'Furniture';

  @override
  String get seedCategoryHousehold => 'Household goods';

  @override
  String get seedCategoryRent => 'Rent';

  @override
  String get seedCategoryElectric => 'Electricity';

  @override
  String get seedCategoryWater => 'Water';

  @override
  String get seedCategoryGas => 'Gas';

  @override
  String get seedCategoryInternet => 'Internet';

  @override
  String get seedCategoryPhone => 'Phone';

  @override
  String get seedCategoryRepair => 'Repairs';

  @override
  String get seedCategoryLaundry => 'Laundry';

  @override
  String get seedCategoryMedicine => 'Medicine';

  @override
  String get seedCategoryHospital => 'Doctor visits';

  @override
  String get seedCategoryDentist => 'Dentist';

  @override
  String get seedCategoryInsurance => 'Insurance';

  @override
  String get seedCategoryMovie => 'Movies';

  @override
  String get seedCategoryMusic => 'Music';

  @override
  String get seedCategoryGame => 'Games';

  @override
  String get seedCategoryBook => 'Books';

  @override
  String get seedCategoryKaraoke => 'Karaoke';

  @override
  String get seedCategoryParty => 'Parties';

  @override
  String get seedCategoryHotel => 'Hotels';

  @override
  String get seedCategorySubscription => 'Subscriptions';

  @override
  String get seedCategoryFlower => 'Flowers';

  @override
  String get seedCategoryBaby => 'Baby';

  @override
  String get seedCategoryParents => 'Parents';

  @override
  String get seedCategoryCharity => 'Charity';

  @override
  String get seedCategoryTemple => 'Temple visits';

  @override
  String get seedCategoryCourse => 'Courses';

  @override
  String get seedCategoryStationery => 'Stationery';

  @override
  String get seedCategoryTax => 'Tax';

  @override
  String get seedCategoryLoan => 'Loan repayment';

  @override
  String get seedCategoryFee => 'Bank fees';

  @override
  String get seedCategoryFine => 'Fines';

  @override
  String get seedIncomeInterest => 'Savings interest';

  @override
  String get seedIncomeDividend => 'Dividends';

  @override
  String get seedIncomeInvest => 'Investment gains';

  @override
  String get seedIncomeBusiness => 'Business';

  @override
  String get seedIncomeRent => 'Rental income';

  @override
  String get seedIncomeSideJob => 'Second job';

  @override
  String get seedIncomeOvertime => 'Overtime';

  @override
  String get seedIncomeCommission => 'Commission';

  @override
  String get seedIncomeTip => 'Tips';

  @override
  String get seedIncomeTeaching => 'Tutoring';

  @override
  String get seedIncomeContent => 'Content creation';

  @override
  String get seedIncomeRoyalty => 'Royalties';

  @override
  String get seedIncomeAllowance => 'Allowance';

  @override
  String get seedIncomePension => 'Pension';

  @override
  String get seedIncomeScholarship => 'Scholarship';

  @override
  String get seedIncomeFamily => 'From family';

  @override
  String get seedIncomeGift => 'Gifts received';

  @override
  String get seedIncomePrize => 'Prizes';

  @override
  String get seedIncomeRefund => 'Refunds';

  @override
  String get seedIncomeCashback => 'Card cashback';

  @override
  String get seedIncomeDebtBack => 'Debts repaid';

  @override
  String get seedIncomeCrypto => 'Crypto';

  @override
  String get catSuggestions => 'Suggestions';

  @override
  String get catSuggestBreakfast => 'Breakfast';

  @override
  String get catSuggestLunch => 'Lunch';

  @override
  String get catSuggestDinner => 'Dinner';

  @override
  String get catSuggestFruit => 'Fruit';

  @override
  String get catSuggestVegetable => 'Vegetables';

  @override
  String get catSuggestCake => 'Sweets';

  @override
  String get catSuggestIceCream => 'Ice cream';

  @override
  String get catSuggestSmoking => 'Tobacco';

  @override
  String get catSuggestFlight => 'Flights';

  @override
  String get catSuggestTrain => 'Train tickets';

  @override
  String get catSuggestCarRental => 'Vehicle rental';

  @override
  String get catSuggestCarWash => 'Car wash';

  @override
  String get catSuggestBicycle => 'Motorbike';

  @override
  String get catSuggestShoes => 'Shoes';

  @override
  String get catSuggestBag => 'Bags';

  @override
  String get catSuggestJewelry => 'Jewellery';

  @override
  String get catSuggestWatch => 'Watches';

  @override
  String get catSuggestToy => 'Toys';

  @override
  String get catSuggestTuition => 'Tuition';

  @override
  String get catSuggestLanguage => 'Languages';

  @override
  String get catSuggestGym => 'Gym';

  @override
  String get catSuggestSwim => 'Swimming';

  @override
  String get catSuggestYoga => 'Yoga';

  @override
  String get catSuggestFootball => 'Football';

  @override
  String get catSuggestMassage => 'Massage';

  @override
  String get catSuggestNails => 'Nails';

  @override
  String get catSuggestVitamin => 'Supplements';

  @override
  String get catSuggestVet => 'Vet';

  @override
  String get catSuggestPetFood => 'Pet food';

  @override
  String get catSuggestHousekeeper => 'Housekeeping';

  @override
  String get catSuggestBuilding => 'Building fees';

  @override
  String get catSuggestTelevision => 'Television';

  @override
  String get catSuggestGarden => 'Plants';

  @override
  String get catSuggestCamera => 'Cameras';

  @override
  String get catSuggestHeadphones => 'Tech accessories';

  @override
  String get catSuggestCloud => 'Cloud storage';

  @override
  String get catSuggestSoftware => 'Software';

  @override
  String get catSuggestConcert => 'Concerts';

  @override
  String get catSuggestTheater => 'Theatre';

  @override
  String get catSuggestBirthday => 'Birthdays';

  @override
  String get catSuggestWedding => 'Weddings';

  @override
  String get catSuggestLuckyMoney => 'Lucky money';

  @override
  String get catSuggestSouvenir => 'Souvenirs';

  @override
  String get catSuggestShipping => 'Shipping';

  @override
  String get catSuggestPrinting => 'Printing';

  @override
  String get catSuggestIncomeOnlineShop => 'Online shop';

  @override
  String get catSuggestIncomeTetBonus => 'Tet bonus';

  @override
  String get catSuggestIncomeProjectBonus => 'Project bonus';

  @override
  String get catSuggestIncomeLuckyMoneyIn => 'Lucky money';

  @override
  String get catSuggestIncomeMealAllowance => 'Meal allowance';

  @override
  String get catSuggestIncomeTravelAllowance => 'Travel allowance';

  @override
  String get catSuggestIncomeConsulting => 'Consulting';

  @override
  String get catSuggestIncomeDesign => 'Design';

  @override
  String get catSuggestIncomeCoding => 'Programming';

  @override
  String get catSuggestIncomeWriting => 'Writing';

  @override
  String get catSuggestIncomeTranslation => 'Translation';

  @override
  String get catSuggestIncomePhotography => 'Photography';

  @override
  String get catSuggestIncomeDriving => 'Driving';

  @override
  String get catSuggestIncomeCourier => 'Deliveries';

  @override
  String get catSuggestIncomeRoomRent => 'Room rental';

  @override
  String get catSuggestIncomeSecondHand => 'Second-hand sales';

  @override
  String get catSuggestIncomeTaxRefund => 'Tax refund';

  @override
  String get catSuggestIncomeClaim => 'Insurance payout';

  @override
  String get catSuggestIncomeCompensation => 'Compensation';

  @override
  String get catSuggestIncomeAffiliate => 'Affiliate income';

  @override
  String get catSuggestIncomeAds => 'Advertising';

  @override
  String get catSuggestIncomeGoldSale => 'Gold sales';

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
  String get seedCategoryOther => 'Unknown';

  @override
  String get seedCategoryOtherOld => 'Other';

  @override
  String get seedCategorySalary => 'Salary';

  @override
  String get seedCategoryBonus => 'Bonus';

  @override
  String get seedCategorySelling => 'Selling things';

  @override
  String get seedCategoryFreelance => 'Freelance';

  @override
  String get seedCategoryOtherIncome => 'Unknown';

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
  String get applePaySetup => 'Create';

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
      'Hold an item, then drag to change the order. New items go to the end.';

  @override
  String get budgetAlert50 => 'At 50%';

  @override
  String get logRemindTitle => 'Spending reminders';

  @override
  String get logRemindInfo =>
      'Penny reminds you to write down your spending every day at the times you pick, even when you do not open the app.\n\nTap the notification to go straight to adding a transaction.\n\nThese reminders are not listed on the Notifications screen.';

  @override
  String get logRemindOn => 'Remind me daily';

  @override
  String get logRemindTimes => 'Reminder times';

  @override
  String get logRemindMorning => 'Morning';

  @override
  String get logRemindNoon => 'Midday';

  @override
  String get logRemindEvening => 'Evening';

  @override
  String get logNoticeMorning =>
      'Bought anything this morning? Writing it down takes seconds.';

  @override
  String get logNoticeNoon =>
      'Done with lunch? Write down what you just spent.';

  @override
  String get logNoticeEvening =>
      'Shopping done? Write down what you spent today.';

  @override
  String get categoriesMain => 'Main';

  @override
  String get categoriesSecondary => 'Secondary';

  @override
  String get categoriesToMain => 'Move to Main';

  @override
  String get categoriesToSecondary => 'Move to Secondary';

  @override
  String get bankHandoffTitle => 'The QR code is in Photos';

  @override
  String bankHandoffStep1(String bank) {
    return 'Tap Open $bank below.';
  }

  @override
  String bankHandoffStep2(String bank) {
    return 'In $bank, choose Scan QR, then pick a picture from the library.';
  }

  @override
  String get bankHandoffStep3 =>
      'Pick the newest picture. The payee, amount and message fill in by themselves.';

  @override
  String get bankHandoffStep3Paste =>
      'Pick the newest picture, then paste the copied amount.';

  @override
  String bankHandoffOpen(String bank) {
    return 'Open $bank';
  }

  @override
  String get applePayNewStep1 =>
      'Tap Create below. If there is an Edit button at the top, tap it.';

  @override
  String get applePayNewStep2 =>
      'Choose Automation, scroll down and choose Wallet.';

  @override
  String get applePayNewStep3 =>
      'In the search field at the bottom, search for Penny and choose Ghi vào Penny.';

  @override
  String get applePayNewStep4 =>
      'Tap the Số tiền field, tap Select Variable, choose Transaction, tap Transaction again and choose Amount. Do the same for the Nơi mua field and choose Merchant.';

  @override
  String get applePayNewStep5 =>
      'Tap the back button to save. Next time you pay, Penny opens by itself.';

  @override
  String get detailPlace => 'Location';

  @override
  String get placeNone => 'None';

  @override
  String get placeHint => 'Shop name, address';

  @override
  String get placeUseCurrent => 'Use current location';

  @override
  String get placeLocating => 'Getting your location';

  @override
  String get placeOpenMap => 'Open in Maps';

  @override
  String get placeFailed =>
      'Could not get your location. You can type the place instead.';

  @override
  String get permissionLocation => 'Location';

  @override
  String get permissionLocationWhy =>
      'Penny needs your location to note where you spent when you add a transaction. You turned this off, so only Settings can turn it back on.';

  @override
  String get signInRunning => 'Signing in…';

  @override
  String get signInCloudTitle => 'A copy in the cloud';

  @override
  String get signInCloudBody =>
      'Syncs by itself every 6 hours. Lose the phone, keep the data.';

  @override
  String get signInDevicesTitle => 'Use it on more phones';

  @override
  String get signInDevicesBody =>
      'Sign in with the same account on another phone to see everything.';

  @override
  String get signInLocalTitle => 'Your data stays on the phone';

  @override
  String get signInLocalBody => 'Signing out deletes nothing here.';

  @override
  String get signInOptional => 'Penny works the same without signing in.';

  @override
  String get quickNoteTitle => 'Quick note';

  @override
  String get quickNoteClear => 'Clear history';

  @override
  String get quickNoteClearBody =>
      'Every message in this chat is removed. Saved transactions stay.';

  @override
  String get quickNoteInfo =>
      'Write a sentence such as “coffee 45k” or “grab 60k yesterday, lunch 50k”. Penny reads the amount, day and category, then opens them for you to change the title, category and source.\n\nA transaction is recorded only when you tap Save. What you write stays in this chat on this phone, and is synced to the cloud when you are signed in, until you clear it.\n\nTap the microphone to speak instead of typing. The phone recognises speech itself when it can; if not, the sound goes to Apple or Google. Penny keeps no sound.\n\nA sentence the phone cannot read alone may go to Google\'s Gemini; turn that off in Settings → Data.';

  @override
  String get quickNoteHint => 'Coffee 45k';

  @override
  String get quickNoteEmptyTitle => 'Write a sentence, Penny fills it in';

  @override
  String get quickNoteEmptyBody => 'You check it before it is saved.';

  @override
  String get quickNoteExampleOne => 'Pho 45k';

  @override
  String get quickNoteExampleTwo => 'Grab 60k yesterday';

  @override
  String get quickNoteExampleThree => 'Salary 20tr';

  @override
  String get quickNoteSend => 'Send';

  @override
  String get quickNoteSpeak => 'Speak';

  @override
  String get quickNoteCancelSpeaking => 'Cancel, drop what was said';

  @override
  String get quickNoteStopSpeaking => 'Stop listening';

  @override
  String get quickNoteListening => 'Listening…';

  @override
  String get quickNoteHeardNothing => 'Penny did not hear anything';

  @override
  String get quickNoteVoiceFailed => 'Could not listen. Try again or type it.';

  @override
  String get permissionVoice => 'Microphone and Speech Recognition';

  @override
  String get permissionVoiceWhy =>
      'Penny needs both to turn what you say into text in Quick note. You turned one off, so only Settings can turn it back on.';

  @override
  String get quickNoteUnclear =>
      'Not clear. Write the amount too, such as “coffee 45k”.';

  @override
  String get quickNoteReading => 'Reading…';

  @override
  String get quickNoteSaved => 'Saved';

  @override
  String get quickNoteCheckTitle => 'Check the transaction';

  @override
  String get quickNoteMore => 'More details';

  @override
  String get quickNoteOpen => 'View';

  @override
  String get quickNoteAiTag => 'Penny AI';

  @override
  String get scanBillReading => 'Reading the bill…';

  @override
  String get scanBillNothing => 'Could not read the bill. Please fill it in.';

  @override
  String get settingsAi => 'Let Gemini help read';

  @override
  String get settingsAiInfo =>
      'When the phone cannot read something alone, Penny can ask Google\'s Gemini.\n\nSent: the sentence you wrote or the transaction\'s title, today\'s date and your category names. When scanning a bill, the bill photo too.\n\nNot sent: saved transactions, balances and accounts.\n\nPenny uses the free tier, so Google may use this content to improve its products, and people may read it. Do not send private information. Google requires users to be 18 or older.\n\nTurned off, Penny still reads on the phone.';

  @override
  String get onboardingRecordBodyAndroid =>
      'Type it in, or write a sentence like “coffee 45k” and Penny fills it in.';

  @override
  String get settingsBiometricAndroid => 'Lock with fingerprint or PIN';

  @override
  String get exportWhereHintAndroid =>
      'Choose where to save or send it: Drive, Gmail, Zalo…';

  @override
  String permissionStepPickAndroid(String name) {
    return 'Choose Permissions, then $name';
  }

  @override
  String get permissionStepTurnOnAndroid =>
      'Choose Allow, then come back to Penny';

  @override
  String get syncNeedsUnlockAndroid =>
      'Confirm with your fingerprint to keep syncing';

  @override
  String get permissionVoiceAndroid => 'Microphone';

  @override
  String get permissionVoiceWhyAndroid =>
      'Penny needs it to turn what you say into text in Quick note. You turned it off, so only Settings can turn it back on.';
}
