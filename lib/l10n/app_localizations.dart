import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// App name
  ///
  /// In vi, this message translates to:
  /// **'Penny'**
  String get appName;

  /// Dismiss a dialog or sheet
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get commonCancel;

  /// Close button label
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get commonClose;

  /// Back button label
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// Generic failure with a retry hint
  ///
  /// In vi, this message translates to:
  /// **'Chưa xong. Thử lại.'**
  String get commonFailed;

  /// Currency after an amount
  ///
  /// In vi, this message translates to:
  /// **'đ'**
  String get currencySuffix;

  /// First-launch storage question
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu của bạn lưu ở đâu?'**
  String get storageTitle;

  /// Under the storage question
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể đổi lại sau trong Cài đặt.'**
  String get storageSubtitle;

  /// Local-only option title
  ///
  /// In vi, this message translates to:
  /// **'Chỉ trên máy này'**
  String get storageLocalTitle;

  /// Local-only option body
  ///
  /// In vi, this message translates to:
  /// **'Không cần tài khoản. Dữ liệu không rời máy; nhớ sao lưu định kỳ.'**
  String get storageLocalBody;

  /// Cloud option title
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ đám mây'**
  String get storageCloudTitle;

  /// Cloud option body
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập Google hoặc Apple, dùng trên nhiều máy.'**
  String get storageCloudBody;

  /// Badge on the cloud option until it ships
  ///
  /// In vi, this message translates to:
  /// **'Sắp có'**
  String get storageCloudSoon;

  /// Confirm the storage choice
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get storageContinue;

  /// Lock screen headline, two lines
  ///
  /// In vi, this message translates to:
  /// **'Sổ chi tiêu\nđang được khoá'**
  String get lockTitle;

  /// Lock screen button
  ///
  /// In vi, this message translates to:
  /// **'Mở khoá'**
  String get lockUnlock;

  /// Reason shown in the system biometric prompt
  ///
  /// In vi, this message translates to:
  /// **'Mở khoá Penny'**
  String get lockReason;

  /// Unlock failed or was cancelled
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được. Thử lại.'**
  String get lockFailed;

  /// Month title on Home
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}'**
  String homeMonth(int month);

  /// Semantics label of the previous-month arrow
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get homePreviousMonth;

  /// Semantics label of the next-month arrow
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get homeNextMonth;

  /// Balance card label
  ///
  /// In vi, this message translates to:
  /// **'CÒN LẠI THÁNG NÀY'**
  String get homeRemaining;

  /// Income label on the balance card
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get homeIncome;

  /// Spending label on the balance card
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get homeSpent;

  /// Savings line on the balance card
  ///
  /// In vi, this message translates to:
  /// **'Để dành'**
  String get homeSaved;

  /// Card payment line on the balance card
  ///
  /// In vi, this message translates to:
  /// **'Trả thẻ'**
  String get homeCard;

  /// Header of the month list
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get homeRecent;

  /// Empty month title
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào'**
  String get homeEmptyTitle;

  /// Empty month body
  ///
  /// In vi, this message translates to:
  /// **'Bấm + để ghi khoản chi đầu tiên của tháng.'**
  String get homeEmptyBody;

  /// After a swipe to delete
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá giao dịch'**
  String get homeDeleted;

  /// Bottom navigation
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navHome;

  /// Bottom navigation add button
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch'**
  String get navAdd;

  /// Bottom navigation
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get navStats;

  /// Bottom navigation
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get navSettings;

  /// Add screen segment
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get addExpense;

  /// Add screen segment
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get addIncome;

  /// Above the amount field
  ///
  /// In vi, this message translates to:
  /// **'SỐ TIỀN'**
  String get addAmountLabel;

  /// Validation
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền'**
  String get addAmountMissing;

  /// Validation
  ///
  /// In vi, this message translates to:
  /// **'Chọn một danh mục'**
  String get addCategoryMissing;

  /// Last tile of the category grid
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get addNewCategory;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get addWallet;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get addDate;

  /// Date row value for today
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get addToday;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get addNote;

  /// Note field hint
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get addNoteHint;

  /// Primary button
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get addSave;

  /// Save failed
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được. Thử lại.'**
  String get addSaveFailed;

  /// Add category screen title
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục'**
  String get catTitle;

  /// Field label
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục'**
  String get catNameLabel;

  /// Field hint
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Du lịch'**
  String get catNameHint;

  /// Validation
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên danh mục'**
  String get catNameMissing;

  /// Semantics label of one icon choice
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng {index}'**
  String catIconLabel(int index);

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'ÁP DỤNG'**
  String get catScopeHeader;

  /// Default scope
  ///
  /// In vi, this message translates to:
  /// **'Tháng này và các tháng sau'**
  String get catScopeLater;

  /// Default scope body
  ///
  /// In vi, this message translates to:
  /// **'Tháng mới vẫn có danh mục này'**
  String get catScopeLaterBody;

  /// Badge on the default scope
  ///
  /// In vi, this message translates to:
  /// **'Mặc định'**
  String get catScopeDefault;

  /// One-month scope
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tháng {month}'**
  String catScopeOnly(int month);

  /// One-month scope body
  ///
  /// In vi, this message translates to:
  /// **'Sang tháng sau sẽ không còn'**
  String get catScopeOnlyBody;

  /// Switch label
  ///
  /// In vi, this message translates to:
  /// **'Tính vào ngân sách ngày'**
  String get catBudget;

  /// Switch description
  ///
  /// In vi, this message translates to:
  /// **'Tắt cho khoản lớn, không thường xuyên'**
  String get catBudgetBody;

  /// Primary button
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục'**
  String get catAdd;

  /// Add category failed
  ///
  /// In vi, this message translates to:
  /// **'Chưa thêm được. Thử lại.'**
  String get catAddFailed;

  /// Statistics total label
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CHI'**
  String get statsSpent;

  /// Statistics empty state
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản chi nào trong tháng này'**
  String get statsEmpty;

  /// Text alternative for the donut
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu theo danh mục: {summary}'**
  String statsChartSummary(String summary);

  /// Share of the month
  ///
  /// In vi, this message translates to:
  /// **'{percent}%'**
  String statsPercent(int percent);

  /// Under the storage mode in Settings
  ///
  /// In vi, this message translates to:
  /// **'Không đồng bộ lên cloud'**
  String get settingsStorageBody;

  /// Backup button
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu'**
  String get settingsBackup;

  /// Restore button
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get settingsRestore;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'BẢO MẬT'**
  String get settingsSecurity;

  /// Switch label
  ///
  /// In vi, this message translates to:
  /// **'Face ID / vân tay'**
  String get settingsBiometric;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsAppearance;

  /// Theme follows the system
  ///
  /// In vi, this message translates to:
  /// **'Tự động'**
  String get themeSystem;

  /// Light theme
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// Dark theme
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// Destructive link
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu trên máy'**
  String get settingsDeleteAll;

  /// Confirm title
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu?'**
  String get deleteAllTitle;

  /// Confirm body
  ///
  /// In vi, this message translates to:
  /// **'Mọi giao dịch trên máy này sẽ mất và không khôi phục được, trừ khi bạn có bản sao lưu.'**
  String get deleteAllBody;

  /// Confirm button
  ///
  /// In vi, this message translates to:
  /// **'Xoá hết'**
  String get deleteAllConfirm;

  /// After deleting
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá toàn bộ dữ liệu'**
  String get deleteAllDone;

  /// Export sheet title
  ///
  /// In vi, this message translates to:
  /// **'Đặt mật khẩu cho bản sao lưu'**
  String get backupPasswordTitle;

  /// Export sheet body
  ///
  /// In vi, this message translates to:
  /// **'Cần mật khẩu này để khôi phục. Penny không lưu lại và không lấy lại được.'**
  String get backupPasswordBody;

  /// Password field hint
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu (ít nhất 8 ký tự)'**
  String get backupPasswordHint;

  /// Validation
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 8 ký tự'**
  String get backupPasswordShort;

  /// Export sheet button
  ///
  /// In vi, this message translates to:
  /// **'Tạo bản sao lưu'**
  String get backupExport;

  /// Restore sheet title
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu bản sao lưu'**
  String get restorePasswordTitle;

  /// Restore sheet body
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu hiện tại trên máy sẽ được thay bằng dữ liệu trong bản sao lưu.'**
  String get restoreWarning;

  /// After export
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo bản sao lưu'**
  String get backupDone;

  /// After restore
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục {count} giao dịch'**
  String restoreDone(int count);

  /// Restore failed: password
  ///
  /// In vi, this message translates to:
  /// **'Sai mật khẩu'**
  String get backupWrongPassword;

  /// Restore failed: file
  ///
  /// In vi, this message translates to:
  /// **'Tệp này không phải bản sao lưu Penny'**
  String get backupInvalid;

  /// Backup or restore failed
  ///
  /// In vi, this message translates to:
  /// **'Chưa xong. Thử lại.'**
  String get backupFailed;

  /// Settings row label
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguage;

  /// Vietnamese, always written in Vietnamese
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVi;

  /// English, always written in English
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEn;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
