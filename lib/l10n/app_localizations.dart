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

  /// Tooltip and screen-reader label of the info icon beside a section title; it opens a sheet with that section's explanation
  ///
  /// In vi, this message translates to:
  /// **'Xem giải thích'**
  String get infoButtonLabel;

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

  /// Sign-in screen title
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để đồng bộ'**
  String get storageSignInTitle;

  /// Sign in with Apple button
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Apple'**
  String get storageSignInApple;

  /// Sign in with Google button
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get storageSignInGoogle;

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
  /// **'Còn lại tháng này'**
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
  /// **'Tiết kiệm'**
  String get homeSaved;

  /// Investing line on the balance card
  ///
  /// In vi, this message translates to:
  /// **'Đầu tư'**
  String get homeInvested;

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
  /// **'Số tiền'**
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
  /// **'Nguồn tiền'**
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
  /// **'Mô tả'**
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

  /// Section header above the colour choices
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get catToneHeader;

  /// Semantics label of one colour choice
  ///
  /// In vi, this message translates to:
  /// **'Màu {index}'**
  String catToneLabel(int index);

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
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
  /// **'Đã chi'**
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

  /// Settings section header over Face ID, appearance and language
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chỉnh'**
  String get settingsPreferences;

  /// Settings section header over the debug-only aids (demo data, mock scan)
  ///
  /// In vi, this message translates to:
  /// **'Developer options'**
  String get settingsDeveloper;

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

  /// Screen reader label of the bell on a fixed bill or the daily budget row
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đang bật'**
  String get notifyOn;

  /// Screen reader label of the struck bell on a fixed bill or the daily budget row
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đang tắt'**
  String get notifyOff;

  /// Footer of Settings: the app version, build number and environment, e.g. DEV - 1.0.0 (5)
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version}'**
  String settingsVersion(String version);

  /// Confirm title
  ///
  /// In vi, this message translates to:
  /// **'Xoá toàn bộ dữ liệu?'**
  String get deleteAllTitle;

  /// Confirm body
  ///
  /// In vi, this message translates to:
  /// **'Mọi giao dịch và đoạn chat ghi nhanh trên máy này sẽ mất và không khôi phục được, trừ khi bạn đã đồng bộ lên đám mây.'**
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

  /// Settings section header in cloud mode
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get settingsAccount;

  /// Settings row
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản'**
  String get settingsDeleteAccount;

  /// Confirm dialog title
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản?'**
  String get deleteAccountTitle;

  /// Confirm dialog body
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản, mọi dữ liệu trên cloud và đoạn chat ghi nhanh sẽ bị xoá vĩnh viễn. Bạn cần đăng nhập lại một lần để xác nhận.'**
  String get deleteAccountBody;

  /// Confirm dialog button
  ///
  /// In vi, this message translates to:
  /// **'Xoá vĩnh viễn'**
  String get deleteAccountConfirm;

  /// Notice after deletion
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá tài khoản'**
  String get deleteAccountDone;

  /// Notice when another account signed in
  ///
  /// In vi, this message translates to:
  /// **'Hãy đăng nhập đúng tài khoản cần xoá.'**
  String get deleteAccountWrong;

  /// Settings row label
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguage;

  /// Settings row: the sound of top notices
  ///
  /// In vi, this message translates to:
  /// **'Âm thông báo'**
  String get settingsNoticeSound;

  /// Notice sound set, the lightest
  ///
  /// In vi, this message translates to:
  /// **'Nhẹ'**
  String get noticeSoundAir;

  /// Notice sound set of water drops
  ///
  /// In vi, this message translates to:
  /// **'Giọt nước'**
  String get noticeSoundDrop;

  /// Notice sound set of small bells
  ///
  /// In vi, this message translates to:
  /// **'Chuông nhỏ'**
  String get noticeSoundChime;

  /// No notice sound
  ///
  /// In vi, this message translates to:
  /// **'Tắt'**
  String get noticeSoundOff;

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

  /// Save button
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commonSave;

  /// Delete button
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get commonDelete;

  /// Edit button
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get commonEdit;

  /// Share button
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get commonShare;

  /// Done button
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get commonDone;

  /// QR scan screen title
  ///
  /// In vi, this message translates to:
  /// **'Quét QR'**
  String get scanTitle;

  /// Settings account card title when signed out.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ đám mây'**
  String get accountTitle;

  /// Settings account card line when signed out.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu luôn nằm trên máy. Đăng nhập Google hoặc Apple để đồng bộ lên đám mây và dùng trên máy khác.'**
  String get accountSignedOutBody;

  /// Button that opens the Apple / Google sign-in sheet.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get accountSignIn;

  /// Settings row and account screen title when signed in.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng nhập'**
  String get accountSignedIn;

  /// Button that signs out.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get accountSignOut;

  /// Sign-out confirmation title.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi Penny?'**
  String get accountSignOutTitle;

  /// Sign-out confirmation body: local data is kept.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu vẫn nằm trên máy này và trong tài khoản.'**
  String get accountSignOutBody;

  /// Notice when sign-in is tapped before cloud sync is set up.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập sẽ dùng được khi Penny bật đồng bộ đám mây.'**
  String get accountSoon;

  /// Account card: sync with the cloud copy now
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ ngay'**
  String get syncNow;

  /// Account card: a sync is running
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ…'**
  String get syncRunning;

  /// Account card: signed in, no sync finished yet
  ///
  /// In vi, this message translates to:
  /// **'Chưa đồng bộ lần nào'**
  String get syncNever;

  /// Account card: the unlock ran out; Sync now asks for Face ID
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận Face ID để đồng bộ tiếp'**
  String get syncNeedsUnlock;

  /// Account card: the last sync failed
  ///
  /// In vi, this message translates to:
  /// **'Lần đồng bộ trước chưa xong, Penny sẽ thử lại'**
  String get syncFailed;

  /// Notice after a sync the user started
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ'**
  String get syncDone;

  /// Notice: sync could not reach the server
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để đồng bộ'**
  String get syncOffline;

  /// Notice: the device key is gone, the user was signed out
  ///
  /// In vi, this message translates to:
  /// **'Khoá trên máy này không còn dùng được. Hãy đăng nhập lại để đồng bộ.'**
  String get syncSignInAgain;

  /// Account card: how often the automatic sync runs
  ///
  /// In vi, this message translates to:
  /// **'Tự đồng bộ 6 tiếng một lần'**
  String get syncAuto;

  /// Account card: when this device last synced
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ lần cuối {time}'**
  String syncLast(String time);

  /// Hoá đơn mode when the camera cannot start (refused, or no camera).
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera. Bật quyền camera trong Cài đặt của máy, hoặc chọn Từ ảnh.'**
  String get scanReceiptNoCamera;

  /// Camera screen switch: read a payment QR code.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR'**
  String get scanModeQr;

  /// Camera screen switch: photograph a bill.
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get scanModeReceipt;

  /// Hint over the camera in bill photo mode.
  ///
  /// In vi, this message translates to:
  /// **'Để cả tờ hoá đơn trong khung hình'**
  String get scanReceiptHint;

  /// Button that takes the bill photo.
  ///
  /// In vi, this message translates to:
  /// **'Chụp'**
  String get scanReceiptShoot;

  /// Under the fixed scan frame
  ///
  /// In vi, this message translates to:
  /// **'Đưa mã QR thanh toán vào khung'**
  String get scanHint;

  /// Decode a QR from a picture
  ///
  /// In vi, this message translates to:
  /// **'Từ ảnh'**
  String get scanFromPhoto;

  /// Picked image had no code
  ///
  /// In vi, this message translates to:
  /// **'Không thấy mã QR trong ảnh'**
  String get scanNoCode;

  /// Camera permission denied
  ///
  /// In vi, this message translates to:
  /// **'Penny cần quyền camera để quét mã. Bật trong Cài đặt của máy.'**
  String get scanCameraDenied;

  /// The camera did not start for a reason other than its permission
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera. Bạn có thể chọn mã QR từ ảnh.'**
  String get scanCameraFailed;

  /// One-time QR refused for a fixed bill
  ///
  /// In vi, this message translates to:
  /// **'Mã này chỉ dùng cho một lần thanh toán nên không lưu làm khoản chi cố định được'**
  String get qrOneTime;

  /// Fixed bills list and section title
  ///
  /// In vi, this message translates to:
  /// **'Thu chi cố định'**
  String get fixedBillsTitle;

  /// Empty fixed bills list
  ///
  /// In vi, this message translates to:
  /// **'Lưu tiền nhà, điện, nước để trả nhanh mỗi kỳ'**
  String get fixedBillsEmpty;

  /// Add fixed bill screen title and button
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản chi cố định'**
  String get fixedBillAdd;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'MÃ QR'**
  String get fixedBillQr;

  /// Replace the QR by camera
  ///
  /// In vi, this message translates to:
  /// **'Quét lại'**
  String get fixedBillRescan;

  /// Placeholder before a code is scanned
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mã QR'**
  String get fixedBillNoQr;

  /// Scan the first QR
  ///
  /// In vi, this message translates to:
  /// **'Quét mã'**
  String get fixedBillScan;

  /// Field label
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get fixedBillName;

  /// Name hint
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Tiền nhà'**
  String get fixedBillNameHint;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get fixedBillAmountMode;

  /// Same amount each time
  ///
  /// In vi, this message translates to:
  /// **'Cố định'**
  String get amountFixed;

  /// Prefill last amount
  ///
  /// In vi, this message translates to:
  /// **'Như lần trước'**
  String get amountLast;

  /// No prefill
  ///
  /// In vi, this message translates to:
  /// **'Hỏi mỗi lần'**
  String get amountAsk;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả'**
  String get fixedBillDeadline;

  /// Repeat option
  ///
  /// In vi, this message translates to:
  /// **'Hằng tháng'**
  String get repeatMonthly;

  /// Repeat option
  ///
  /// In vi, this message translates to:
  /// **'Hằng quý'**
  String get repeatQuarterly;

  /// Repeat option
  ///
  /// In vi, this message translates to:
  /// **'Một lần'**
  String get repeatOnce;

  /// Repeat option
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get repeatNone;

  /// Due day row
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get fixedBillDueDay;

  /// Due day value
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String fixedBillDueDayValue(int day);

  /// Due date row for once
  ///
  /// In vi, this message translates to:
  /// **'Ngày đến hạn'**
  String get fixedBillDueDate;

  /// Value not chosen yet
  ///
  /// In vi, this message translates to:
  /// **'Chọn'**
  String get fixedBillPick;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get fixedBillRemind;

  /// Reminder chip
  ///
  /// In vi, this message translates to:
  /// **'3 ngày trước'**
  String get remind3Days;

  /// Reminder chip
  ///
  /// In vi, this message translates to:
  /// **'1 ngày trước'**
  String get remind1Day;

  /// Reminder chip
  ///
  /// In vi, this message translates to:
  /// **'Đúng hạn'**
  String get remindDueDay;

  /// Master switch for one fixed bill's reminders
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhắc trả'**
  String get fixedBillNotify;

  /// Reminder time row
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhắc'**
  String get fixedBillRemindAt;

  /// Overdue switch
  ///
  /// In vi, this message translates to:
  /// **'Nhắc mỗi sáng khi quá hạn'**
  String get fixedBillOverdue;

  /// Overdue switch description
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 7 ngày'**
  String get fixedBillOverdueBody;

  /// Delete confirm body
  ///
  /// In vi, this message translates to:
  /// **'Các giao dịch đã ghi vẫn giữ nguyên.'**
  String get fixedBillDeleteBody;

  /// Account change confirm title
  ///
  /// In vi, this message translates to:
  /// **'Đổi tài khoản nhận tiền?'**
  String get fixedBillAccountChangeTitle;

  /// Account change confirm body
  ///
  /// In vi, this message translates to:
  /// **'Từ {from} sang {to}. Các lần trả sau sẽ chuyển vào tài khoản mới.'**
  String fixedBillAccountChangeBody(String from, String to);

  /// Account change confirm button
  ///
  /// In vi, this message translates to:
  /// **'Đổi tài khoản'**
  String get fixedBillAccountChangeConfirm;

  /// Badge on a fixed bill row
  ///
  /// In vi, this message translates to:
  /// **'Đã trả kỳ này'**
  String get fixedBillPaidThisPeriod;

  /// Due label on a row
  ///
  /// In vi, this message translates to:
  /// **'Hạn {date}'**
  String fixedBillDueIn(String date);

  /// After save
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu khoản cố định'**
  String get fixedBillSaved;

  /// QR confirm screen title
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thanh toán'**
  String get confirmTitle;

  /// Recipient label
  ///
  /// In vi, this message translates to:
  /// **'Chuyển đến'**
  String get confirmTo;

  /// Primary button: saves the payment and opens the picked source's bank app; short, to fit beside Đã trả
  ///
  /// In vi, this message translates to:
  /// **'Trả ngay'**
  String get confirmPayButton;

  /// Primary button without a known bank
  ///
  /// In vi, this message translates to:
  /// **'Lưu & mở ngân hàng'**
  String get confirmPayNoBank;

  /// Switch on the confirm screen
  ///
  /// In vi, this message translates to:
  /// **'Chi cố định'**
  String get confirmFixedSwitch;

  /// Switch off confirm
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khoản chi cố định này?'**
  String get confirmRemoveFixedTitle;

  /// After opening the bank app
  ///
  /// In vi, this message translates to:
  /// **'Đã chép số tiền, dán vào ứng dụng ngân hàng'**
  String get confirmAmountCopied;

  /// Notice after the amount-filled QR is saved to Photos and the bank app opens.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mã QR kèm số tiền vào Ảnh. Trong app ngân hàng chọn Quét QR → Ảnh để tự điền.'**
  String get confirmQrInPhotos;

  /// Bank app launch failed
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ứng dụng ngân hàng. Mở thủ công và quét lại mã.'**
  String get confirmBankMissing;

  /// Home section header
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận'**
  String get pendingHeader;

  /// Resume sheet question
  ///
  /// In vi, this message translates to:
  /// **'Đã trả {amount} cho {name}?'**
  String pendingQuestion(String amount, String name);

  /// Confirm button
  ///
  /// In vi, this message translates to:
  /// **'Đã trả'**
  String get pendingPaid;

  /// Reject pending
  ///
  /// In vi, this message translates to:
  /// **'Không phải'**
  String get pendingNotThis;

  /// After confirming
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận thanh toán'**
  String get pendingConfirmed;

  /// After rejecting
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ giao dịch chờ'**
  String get pendingRemoved;

  /// Budget screen title
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách ngày'**
  String get budgetTitle;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày'**
  String get budgetAmount;

  /// Custom amount hint
  ///
  /// In vi, this message translates to:
  /// **'Số khác'**
  String get budgetCustomHint;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get budgetAlerts;

  /// Master switch for the daily budget notifications
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ngân sách ngày'**
  String get budgetNotify;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Khi dùng 80%'**
  String get budgetAlert80;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Khi dùng 100%'**
  String get budgetAlertOver;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Ẩn số tiền trên màn hình khoá'**
  String get budgetHideAmounts;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Không tính vào ngân sách'**
  String get budgetExcluded;

  /// Destructive link
  ///
  /// In vi, this message translates to:
  /// **'Xoá ngân sách ngày'**
  String get budgetOff;

  /// Home row label
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get budgetHomeToday;

  /// Home savings or investing card with no target yet: invites to set one
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập mục tiêu'**
  String get homeGoalSetUp;

  /// Notification body, amounts hidden
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng {percent}% ngân sách hôm nay'**
  String budgetNoticeUsedHidden(int percent);

  /// Notification body, amounts hidden
  ///
  /// In vi, this message translates to:
  /// **'Đã chạm ngân sách hôm nay — mở Penny để xem'**
  String get budgetNoticeOverHidden;

  /// Notification body with amounts
  ///
  /// In vi, this message translates to:
  /// **'Đã chi {spent} trên {limit} hôm nay'**
  String budgetNoticeUsed(String spent, String limit);

  /// Notification body with amounts
  ///
  /// In vi, this message translates to:
  /// **'Đã chi {spent}, vượt {over}'**
  String budgetNoticeOver(String spent, String over);

  /// Notification body with amounts, spending exactly at the limit
  ///
  /// In vi, this message translates to:
  /// **'Đã chi {spent}, chạm đủ ngân sách hôm nay'**
  String budgetNoticeReached(String spent);

  /// Bill reminder before the due day
  ///
  /// In vi, this message translates to:
  /// **'{name} đến hạn sau {days} ngày'**
  String billNoticeBefore(String name, int days);

  /// Bill reminder one day before
  ///
  /// In vi, this message translates to:
  /// **'{name} đến hạn ngày mai'**
  String billNoticeTomorrow(String name);

  /// Bill reminder on the day
  ///
  /// In vi, this message translates to:
  /// **'{name} đến hạn hôm nay'**
  String billNoticeDue(String name);

  /// Overdue reminder
  ///
  /// In vi, this message translates to:
  /// **'{name} đã quá hạn'**
  String billNoticeOverdue(String name);

  /// Chart picker
  ///
  /// In vi, this message translates to:
  /// **'Tròn'**
  String get chartDonut;

  /// Chart picker
  ///
  /// In vi, this message translates to:
  /// **'Cột'**
  String get chartBars;

  /// Chart picker
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get chartDaily;

  /// Chart picker
  ///
  /// In vi, this message translates to:
  /// **'6 tháng'**
  String get chartTrend;

  /// Comparison
  ///
  /// In vi, this message translates to:
  /// **'Nhiều hơn tháng trước {percent}%'**
  String statsVsLastMonthUp(int percent);

  /// Comparison
  ///
  /// In vi, this message translates to:
  /// **'Ít hơn tháng trước {percent}%'**
  String statsVsLastMonthDown(int percent);

  /// Comparison
  ///
  /// In vi, this message translates to:
  /// **'Bằng tháng trước'**
  String get statsVsLastMonthSame;

  /// Text alternative for the daily chart
  ///
  /// In vi, this message translates to:
  /// **'Chi theo ngày, cao nhất ngày {day}: {amount}'**
  String statsDailySummary(int day, String amount);

  /// Text alternative for the trend chart
  ///
  /// In vi, this message translates to:
  /// **'Chi 6 tháng gần nhất: {summary}'**
  String statsTrendSummary(String summary);

  /// Trend average label
  ///
  /// In vi, this message translates to:
  /// **'Trung bình {amount}'**
  String statsAverage(String amount);

  /// Search screen title
  ///
  /// In vi, this message translates to:
  /// **'Tìm giao dịch'**
  String get searchTitle;

  /// Search field hint
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hoặc danh mục'**
  String get searchHint;

  /// Filter chip
  ///
  /// In vi, this message translates to:
  /// **'Mọi nguồn tiền'**
  String get searchAllWallets;

  /// Filter chip
  ///
  /// In vi, this message translates to:
  /// **'Mọi danh mục'**
  String get searchAllCategories;

  /// Search empty
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào khớp'**
  String get searchEmpty;

  /// Manage categories title
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categoriesTitle;

  /// Manage categories hint
  ///
  /// In vi, this message translates to:
  /// **'Chạm để sửa, ẩn hoặc chuyển giữa Chính và Phụ. Nhấn giữ một danh mục rồi kéo để đổi thứ tự. Thay đổi áp dụng từ tháng này.'**
  String get categoriesHint;

  /// Restore button
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get categoriesRestore;

  /// Restore confirm body
  ///
  /// In vi, this message translates to:
  /// **'Hiện lại mọi danh mục và trả tên, biểu tượng, nhóm mặc định.'**
  String get categoriesRestoreBody;

  /// Hidden badge
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn'**
  String get categoriesHidden;

  /// Show action
  ///
  /// In vi, this message translates to:
  /// **'Hiện'**
  String get categoriesShow;

  /// Hide action
  ///
  /// In vi, this message translates to:
  /// **'Ẩn'**
  String get categoriesHide;

  /// Transaction detail title
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get detailTitle;

  /// Bill section header
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get detailBill;

  /// Add photo button
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get detailAddPhoto;

  /// Camera option
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get detailCamera;

  /// Library option
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get detailLibrary;

  /// Replace photo
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh'**
  String get detailReplace;

  /// Remove photo
  ///
  /// In vi, this message translates to:
  /// **'Bỏ ảnh'**
  String get detailRemovePhoto;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Nguồn tiền'**
  String get detailWallet;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get detailCategory;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get detailWhen;

  /// Row label
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get detailStatus;

  /// Pending status
  ///
  /// In vi, this message translates to:
  /// **'Chờ xác nhận'**
  String get statusPending;

  /// Paid status
  ///
  /// In vi, this message translates to:
  /// **'Đã trả'**
  String get statusPaid;

  /// Bills grid title
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get billsTitle;

  /// Bills empty
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hoá đơn bạn thêm vào giao dịch sẽ nằm ở đây'**
  String get billsEmpty;

  /// Photo failure
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được ảnh. Thử lại.'**
  String get photoFailed;

  /// Export screen title
  ///
  /// In vi, this message translates to:
  /// **'Xuất dữ liệu'**
  String get exportTitle;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Khoảng thời gian'**
  String get exportRange;

  /// Range option
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get rangeThisMonth;

  /// Range option
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get rangeLastMonth;

  /// Range option
  ///
  /// In vi, this message translates to:
  /// **'3 tháng'**
  String get rangeThreeMonths;

  /// Range option
  ///
  /// In vi, this message translates to:
  /// **'Năm nay'**
  String get rangeThisYear;

  /// Section header
  ///
  /// In vi, this message translates to:
  /// **'Định dạng'**
  String get exportFormat;

  /// Unencrypted warning
  ///
  /// In vi, this message translates to:
  /// **'Tệp CSV và PDF không được mã hoá. Ai có tệp đều đọc được. Để chuyển máy, đăng nhập và đồng bộ.'**
  String get exportWarning;

  /// Export button
  ///
  /// In vi, this message translates to:
  /// **'Xuất'**
  String get exportButton;

  /// Nothing to export
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch trong khoảng này'**
  String get exportEmpty;

  /// After export
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tệp'**
  String get exportDone;

  /// PDF title
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo chi tiêu'**
  String get exportReportTitle;

  /// Column
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get exportColumnDate;

  /// Column
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get exportColumnKind;

  /// Column
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get exportColumnCategory;

  /// Column
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get exportColumnAmount;

  /// Column
  ///
  /// In vi, this message translates to:
  /// **'Nguồn tiền'**
  String get exportColumnWallet;

  /// Column
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get exportColumnNote;

  /// Settings section header
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get settingsData;

  /// Settings section header
  ///
  /// In vi, this message translates to:
  /// **'Quản lý'**
  String get settingsManage;

  /// Settings switch for demo data
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu mẫu'**
  String get settingsDemo;

  /// Demo switch description
  ///
  /// In vi, this message translates to:
  /// **'Xem thử Penny với 3 tháng giao dịch mẫu. Dữ liệu thật vẫn giữ nguyên, tắt để quay lại.'**
  String get settingsDemoBody;

  /// Home banner while demo data is on
  ///
  /// In vi, this message translates to:
  /// **'Đang xem dữ liệu mẫu'**
  String get homeDemoBanner;

  /// Bottom bar tab: transactions list and bills
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get navTransactions;

  /// Home quick action: photo of a bill, then the add screen
  ///
  /// In vi, this message translates to:
  /// **'Chụp hoá đơn'**
  String get homeQuickBill;

  /// Home quick action: the add screen
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get homeQuickManual;

  /// Home banner for pending QR payments
  ///
  /// In vi, this message translates to:
  /// **'{count} khoản chờ xác nhận'**
  String homePendingCount(int count);

  /// Home: latest transactions
  ///
  /// In vi, this message translates to:
  /// **'Gần đây'**
  String get homeRecentTitle;

  /// Home: opens the Transactions tab
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get homeSeeAll;

  /// Month picker sheet title and button label
  ///
  /// In vi, this message translates to:
  /// **'Chọn tháng'**
  String get homePickMonth;

  /// Transactions tab segment
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get txBills;

  /// Bills grid header
  ///
  /// In vi, this message translates to:
  /// **'{month} · {count} hoá đơn'**
  String txMonthBills(String month, int count);

  /// Pending screen title
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận'**
  String get pendingTitle;

  /// Pending screen footer
  ///
  /// In vi, this message translates to:
  /// **'Chụp màn hình biên lai trong app ngân hàng, rồi bấm Khớp bằng biên lai'**
  String get pendingShareHint;

  /// Budget screen: label over the big amount
  ///
  /// In vi, this message translates to:
  /// **'Số tiền mỗi ngày'**
  String get budgetDailyMax;

  /// A ready amount as a short chip (TransactionAmountCard suggestions), thousands
  ///
  /// In vi, this message translates to:
  /// **'{n}k'**
  String amountShortThousand(int n);

  /// A ready amount as a short chip (TransactionAmountCard suggestions), millions
  ///
  /// In vi, this message translates to:
  /// **'{n} tr'**
  String amountShortMillion(int n);

  /// Budget screen row: categories not counted
  ///
  /// In vi, this message translates to:
  /// **'Không tính'**
  String get budgetExcludedRow;

  /// Budget screen: no category left out
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get budgetExcludedNone;

  /// Budget screen today card
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount}'**
  String budgetLeftToday(String amount);

  /// Budget screen today card when over
  ///
  /// In vi, this message translates to:
  /// **'Vượt {amount}'**
  String budgetOverToday(String amount);

  /// Export format option
  ///
  /// In vi, this message translates to:
  /// **'Bảng tính CSV'**
  String get exportCsvTitle;

  /// Export format option
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng Excel, Google Sheets, Numbers'**
  String get exportCsvBody;

  /// Export format option
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo PDF'**
  String get exportPdfTitle;

  /// Export format option
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi tiêu và danh sách giao dịch'**
  String get exportPdfBody;

  /// Under the export button
  ///
  /// In vi, this message translates to:
  /// **'Chọn nơi lưu: Tệp, Google Drive, AirDrop…'**
  String get exportWhereHint;

  /// Tag beside a category Penny picked from the last payment to this payee
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý'**
  String get confirmSuggested;

  /// QR confirm: wallet row
  ///
  /// In vi, this message translates to:
  /// **'Trả từ'**
  String get confirmPayFrom;

  /// QR confirm: category row before one is chosen
  ///
  /// In vi, this message translates to:
  /// **'Chọn danh mục'**
  String get confirmPickCategory;

  /// Fixed bill: the code was read
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc mã QR'**
  String get fixedBillQrRead;

  /// Fixed bill: amount row
  ///
  /// In vi, this message translates to:
  /// **'Mỗi kỳ'**
  String get fixedBillPerPeriod;

  /// Fixed bill add: save button
  ///
  /// In vi, this message translates to:
  /// **'Lưu khoản cố định'**
  String get fixedBillSaveNew;

  /// Fixed bill edit: quiet delete link
  ///
  /// In vi, this message translates to:
  /// **'Xoá khoản này'**
  String get fixedBillDeleteLink;

  /// Detail: label on the bill photo
  ///
  /// In vi, this message translates to:
  /// **'Phóng to'**
  String get detailZoom;

  /// Filter sheet title
  ///
  /// In vi, this message translates to:
  /// **'Lọc giao dịch'**
  String get filterTitle;

  /// Filter button label
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc'**
  String get filterButton;

  /// Filter button label for screen readers when some are on
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc, {count} đang bật'**
  String filterButtonActive(int count);

  /// The filter chip when some groups are on: its name and how many
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc · {count}'**
  String filterButtonCount(int count);

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get filterSort;

  /// Sort option
  ///
  /// In vi, this message translates to:
  /// **'Mới nhất'**
  String get sortNewest;

  /// Sort option
  ///
  /// In vi, this message translates to:
  /// **'Cũ nhất'**
  String get sortOldest;

  /// Sort option
  ///
  /// In vi, this message translates to:
  /// **'Lớn nhất'**
  String get sortLargest;

  /// Sort option
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ nhất'**
  String get sortSmallest;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get filterKind;

  /// Filter option: no narrowing
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get filterAll;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get filterStatus;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hoá đơn'**
  String get filterPhoto;

  /// Filter option
  ///
  /// In vi, this message translates to:
  /// **'Có ảnh'**
  String get filterWithPhoto;

  /// Filter option
  ///
  /// In vi, this message translates to:
  /// **'Không ảnh'**
  String get filterWithoutPhoto;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get filterAmount;

  /// Amount range start
  ///
  /// In vi, this message translates to:
  /// **'Từ'**
  String get filterMin;

  /// Amount range end
  ///
  /// In vi, this message translates to:
  /// **'Đến'**
  String get filterMax;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get filterDays;

  /// Day range when none is picked
  ///
  /// In vi, this message translates to:
  /// **'Cả tháng'**
  String get filterWholeMonth;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get filterCategories;

  /// Filter sheet section
  ///
  /// In vi, this message translates to:
  /// **'Nguồn tiền'**
  String get filterWallets;

  /// Filter sheet: clear every option
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get filterReset;

  /// Filter sheet primary button: applies the filter and closes the sheet
  ///
  /// In vi, this message translates to:
  /// **'Xem kết quả'**
  String get filterShow;

  /// Chip that removes every filter
  ///
  /// In vi, this message translates to:
  /// **'Xoá lọc'**
  String get filterClear;

  /// Empty state when the filter hides everything
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch khớp bộ lọc'**
  String get filterNoMatch;

  /// Active amount chip, only a minimum
  ///
  /// In vi, this message translates to:
  /// **'Từ {amount}'**
  String filterAmountFrom(String amount);

  /// Active amount chip, only a maximum
  ///
  /// In vi, this message translates to:
  /// **'Đến {amount}'**
  String filterAmountTo(String amount);

  /// Chip naming the first of several choices
  ///
  /// In vi, this message translates to:
  /// **'{name} +{count}'**
  String filterCountMore(String name, int count);

  /// Filter sheet status option, short so three fit on one line
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get filterPendingShort;

  /// Detail row: the amount
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get detailAmount;

  /// Edit sheet title; the sheet also switches expense or income
  ///
  /// In vi, this message translates to:
  /// **'Đổi danh mục'**
  String get editCategoryTitle;

  /// Edit sheet title
  ///
  /// In vi, this message translates to:
  /// **'Đổi nguồn tiền'**
  String get editWalletTitle;

  /// Notice after a field of a transaction is edited
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thay đổi'**
  String get editSaved;

  /// Full-width bar under the list/bills switch that opens the filter sheet
  ///
  /// In vi, this message translates to:
  /// **'Lọc & sắp xếp'**
  String get filterBarTitle;

  /// Filter bar subtitle when nothing is filtered
  ///
  /// In vi, this message translates to:
  /// **'Chưa lọc'**
  String get filterBarNone;

  /// Filter bar subtitle: how many filter groups are on
  ///
  /// In vi, this message translates to:
  /// **'{count} đang bật'**
  String filterBarActive(int count);

  /// Home quick action: opens the fixed bills list (rent, power, water); scanning lives in the bottom bar
  ///
  /// In vi, this message translates to:
  /// **'Cố Định'**
  String get homeQuickFixedBills;

  /// Month picker: arrow that shows the year before
  ///
  /// In vi, this message translates to:
  /// **'Năm trước'**
  String get homePreviousYear;

  /// Month picker: arrow that shows the year after
  ///
  /// In vi, this message translates to:
  /// **'Năm sau'**
  String get homeNextYear;

  /// Title of the Apple Pay shortcut guide
  ///
  /// In vi, this message translates to:
  /// **'Tự ghi khi trả Apple Pay'**
  String get applePayTitle;

  /// Apple Pay guide: what the shortcut does
  ///
  /// In vi, this message translates to:
  /// **'Cài một lần trong app Phím tắt. Sau đó mỗi lần bạn chạm iPhone để trả bằng Apple Pay, Penny tự mở với số tiền và nơi mua đã điền sẵn (vẫn sửa được), bạn chọn danh mục rồi Lưu.'**
  String get applePayIntro;

  /// Apple Pay guide: heading over the steps
  ///
  /// In vi, this message translates to:
  /// **'Các bước'**
  String get applePaySteps;

  /// Apple Pay guide step 1
  ///
  /// In vi, this message translates to:
  /// **'Bấm Tạo ngay bên dưới, rồi chọn Giao dịch (iOS 26: Ví).'**
  String get applePayStep1;

  /// Apple Pay guide step 2
  ///
  /// In vi, this message translates to:
  /// **'Chọn thẻ Apple Pay của bạn, chọn Chạy ngay lập tức, rồi bấm Tiếp.'**
  String get applePayStep2;

  /// Apple Pay guide step 3
  ///
  /// In vi, this message translates to:
  /// **'Chọn Tự động hóa trống mới (iOS 26: Tạo phím tắt mới), bấm Thêm tác vụ, tìm Penny, chọn Ghi vào Penny.'**
  String get applePayStep3;

  /// Apple Pay guide step 4
  ///
  /// In vi, this message translates to:
  /// **'Chạm ô Số tiền, chọn Đầu vào phím tắt, chạm lại rồi chọn số tiền (Amount). Làm tương tự với ô Nơi mua, chọn Điểm bán hàng.'**
  String get applePayStep4;

  /// Apple Pay guide step 5
  ///
  /// In vi, this message translates to:
  /// **'Bấm Xong. Lần trả tiền tiếp theo, Penny sẽ tự mở.'**
  String get applePayStep5;

  /// Apple Pay guide: opens the add screen the way the shortcut would
  ///
  /// In vi, this message translates to:
  /// **'Thử ngay'**
  String get applePayTry;

  /// Apple Pay guide: limits
  ///
  /// In vi, this message translates to:
  /// **'Cần iOS 17 trở lên. Chỉ chạy khi chạm thẻ Apple Pay ở quầy thanh toán. iOS không cho app nào tự cài tự động hoá, nên bạn cần tạo một lần theo các bước.'**
  String get applePayLimits;

  /// Grid tile that opens every category in a sheet
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get categoryMore;

  /// Title of the sheet listing every category
  ///
  /// In vi, this message translates to:
  /// **'Tất cả danh mục'**
  String get categoryAllTitle;

  /// Title of the date range sheet
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get rangeTitle;

  /// Range sheet summary before any day is picked
  ///
  /// In vi, this message translates to:
  /// **'Chạm một ngày, hoặc thêm ngày cuối để chọn khoảng'**
  String get rangePickStart;

  /// Range sheet summary after the first day
  ///
  /// In vi, this message translates to:
  /// **'chạm thêm ngày cuối nếu cần khoảng'**
  String get rangePickEnd;

  /// Range preset
  ///
  /// In vi, this message translates to:
  /// **'7 ngày qua'**
  String get rangeLast7;

  /// Range preset
  ///
  /// In vi, this message translates to:
  /// **'30 ngày qua'**
  String get rangeLast30;

  /// Calendar arrow tooltip
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get rangePreviousMonth;

  /// Calendar arrow tooltip
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get rangeNextMonth;

  /// Range sheet confirm button
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
  String get rangeApply;

  /// Under the range picker when Apply is tapped with no day picked
  ///
  /// In vi, this message translates to:
  /// **'Chọn ít nhất một ngày'**
  String get rangeStartMissing;

  /// Range sheet mode: pick days on a calendar
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get rangeModeDays;

  /// Range sheet mode: pick a whole month
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get rangeModeMonth;

  /// Range sheet mode: pick a whole year
  ///
  /// In vi, this message translates to:
  /// **'Năm'**
  String get rangeModeYear;

  /// Filter chip label for a whole year
  ///
  /// In vi, this message translates to:
  /// **'Năm {year}'**
  String rangeYear(String year);

  /// Comparison with the year before
  ///
  /// In vi, this message translates to:
  /// **'Nhiều hơn năm trước {percent}%'**
  String statsVsLastYearUp(int percent);

  /// Comparison with the year before
  ///
  /// In vi, this message translates to:
  /// **'Ít hơn năm trước {percent}%'**
  String statsVsLastYearDown(int percent);

  /// Comparison with the year before
  ///
  /// In vi, this message translates to:
  /// **'Bằng năm trước'**
  String get statsVsLastYearSame;

  /// Comparison with as many days just before
  ///
  /// In vi, this message translates to:
  /// **'Nhiều hơn kỳ trước {percent}%'**
  String statsVsBeforeUp(int percent);

  /// Comparison with as many days just before
  ///
  /// In vi, this message translates to:
  /// **'Ít hơn kỳ trước {percent}%'**
  String statsVsBeforeDown(int percent);

  /// Comparison with as many days just before
  ///
  /// In vi, this message translates to:
  /// **'Bằng kỳ trước'**
  String get statsVsBeforeSame;

  /// Balance card label for a month other than this one; month is its name, upper case
  ///
  /// In vi, this message translates to:
  /// **'Còn lại {month}'**
  String homeRemainingIn(String month);

  /// Onboarding: jump to the storage choice
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get onboardingSkip;

  /// Onboarding: next page
  ///
  /// In vi, this message translates to:
  /// **'Tiếp'**
  String get onboardingNext;

  /// Onboarding: last page button
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get onboardingStart;

  /// Onboarding page 1 title
  ///
  /// In vi, this message translates to:
  /// **'Ghi chi tiêu trong vài giây'**
  String get onboardingRecordTitle;

  /// Onboarding page 1 body
  ///
  /// In vi, this message translates to:
  /// **'Nhập tay, hoặc để Apple Pay gửi số tiền sang Penny.'**
  String get onboardingRecordBody;

  /// Onboarding page 2 title
  ///
  /// In vi, this message translates to:
  /// **'Quét QR, trả tiền nhanh'**
  String get onboardingQrTitle;

  /// Onboarding page 2 body
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR thanh toán: Penny ghi sẵn khoản chi rồi mở app ngân hàng cho bạn.'**
  String get onboardingQrBody;

  /// Onboarding page 3 title
  ///
  /// In vi, this message translates to:
  /// **'Biết tiền đi đâu'**
  String get onboardingInsightTitle;

  /// Onboarding page 3 body
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách ngày, thu chi cố định có nhắc hạn, và biểu đồ theo ngày, tháng, năm.'**
  String get onboardingInsightBody;

  /// Onboarding page indicator, for screen readers
  ///
  /// In vi, this message translates to:
  /// **'Trang {page} trên {total}'**
  String onboardingPage(int page, int total);

  /// Settings switch: send error reports to Firebase Crashlytics
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo lỗi'**
  String get settingsCrashReports;

  /// Sheet explaining what the error report switch sends
  ///
  /// In vi, this message translates to:
  /// **'Bật (mặc định): khi Penny gặp lỗi, máy gửi báo lỗi về Firebase Crashlytics của Google để tìm nguyên nhân. Báo lỗi gồm lỗi gì, ở bước nào, các bước ngay trước đó, đời máy và phiên bản ứng dụng.\n\nPenny không gửi số tiền, ghi chú, người nhận hay ảnh hoá đơn.\n\nTắt: không gửi gì, và xoá các báo lỗi còn chờ trên máy.'**
  String get settingsCrashReportsInfo;

  /// Title shown in place of a screen that failed to build
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được phần này'**
  String get screenErrorTitle;

  /// Under screenErrorTitle: what happened and what to do
  ///
  /// In vi, this message translates to:
  /// **'Penny gặp lỗi khi hiện màn hình. Hãy thử lại.'**
  String get screenErrorBody;

  /// Button that tries the failed thing again
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commonRetry;

  /// Settings switch: let iCloud/computer backups carry Penny's data
  ///
  /// In vi, this message translates to:
  /// **'Đưa vào bản sao lưu iPhone'**
  String get settingsOsBackup;

  /// Sheet explaining what the iPhone backup switch does
  ///
  /// In vi, this message translates to:
  /// **'Bật: mỗi khi iPhone tự sao lưu (iCloud Backup trong Cài đặt iOS, hoặc sao lưu qua máy tính), dữ liệu Penny được chép kèm. Penny không tự tải gì lên.\n\nLấy lại: chỉ khi khôi phục cả iPhone, ví dụ lúc cài máy mới từ bản sao lưu đó.\n\nKhác đồng bộ: đồng bộ cần đăng nhập, chạy mỗi 6 giờ và dùng được trên nhiều máy.\n\nTắt (mặc định): dữ liệu chỉ nằm trên máy này, và trên đám mây nếu bạn đồng bộ.'**
  String get settingsOsBackupInfo;

  /// Bill reminder action: opens the QR confirm screen
  ///
  /// In vi, this message translates to:
  /// **'Trả ngay'**
  String get billActionPayNow;

  /// Bill reminder action: records the payment with the saved amount
  ///
  /// In vi, this message translates to:
  /// **'Đã trả'**
  String get billActionPaid;

  /// Fixed bill: saves the QR code as a picture to Photos
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh QR'**
  String get fixedBillSaveQr;

  /// After the QR image is saved
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ảnh QR vào Ảnh'**
  String get fixedBillQrSaved;

  /// Photos permission refused
  ///
  /// In vi, this message translates to:
  /// **'Penny chưa được phép lưu vào Ảnh. Bật trong Cài đặt iPhone.'**
  String get photosDenied;

  /// Settings switch: copy bill photos into a Penny album in Photos
  ///
  /// In vi, this message translates to:
  /// **'Lưu hoá đơn vào album Penny'**
  String get settingsBillAlbum;

  /// Sheet explaining what the bill album switch does
  ///
  /// In vi, this message translates to:
  /// **'Bật: mỗi ảnh hoá đơn bạn chụp hoặc chọn được chép thêm vào album \"Penny\" trong ứng dụng Ảnh. Cần quyền truy cập Ảnh.\n\nẢnh trong album thuộc thư viện Ảnh: nếu bật iCloud Ảnh, iOS có thể tải chúng lên iCloud, và xoá giao dịch không xoá ảnh trong album.\n\nTắt (mặc định): ảnh hoá đơn chỉ nằm trong Penny, và trên đám mây nếu bạn đồng bộ.'**
  String get settingsBillAlbumInfo;

  /// Pending screen: pick a receipt screenshot to confirm a payment
  ///
  /// In vi, this message translates to:
  /// **'Khớp bằng biên lai'**
  String get receiptFromPhoto;

  /// Receipt OCR found no amount
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được số tiền trên ảnh này'**
  String get receiptNoAmount;

  /// Receipt already matched before
  ///
  /// In vi, this message translates to:
  /// **'Biên lai này đã dùng để xác nhận rồi'**
  String get receiptUsed;

  /// Receipt matched a pending payment
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận {amount} bằng biên lai'**
  String receiptMatched(String amount);

  /// Receipt matched nothing
  ///
  /// In vi, this message translates to:
  /// **'Không có khoản chờ nào {amount} quanh giờ trên biên lai'**
  String receiptNoMatch(String amount);

  /// Several pending payments match one receipt
  ///
  /// In vi, this message translates to:
  /// **'Biên lai này cho khoản nào?'**
  String get receiptPickTitle;

  /// Title of the payment methods guide
  ///
  /// In vi, this message translates to:
  /// **'Hình thức thanh toán'**
  String get paymentMethodsTitle;

  /// Payment methods guide: one line under the title
  ///
  /// In vi, this message translates to:
  /// **'Mỗi cách trả tiền có một cách ghi vào Penny nhanh nhất.'**
  String get paymentMethodsIntro;

  /// Payment method: cash
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get paymentCashTitle;

  /// How to record a cash payment
  ///
  /// In vi, this message translates to:
  /// **'Bấm Nhập tay, gõ số tiền, chọn danh mục rồi Lưu.'**
  String get paymentCashBody;

  /// Payment method: payment QR or bank transfer
  ///
  /// In vi, this message translates to:
  /// **'QR thanh toán, chuyển khoản'**
  String get paymentQrTitle;

  /// How to record a QR or bank transfer payment
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR trong Penny: Penny ghi sẵn khoản chi rồi mở app ngân hàng. Trả xong, bấm Đã trả, hoặc chia sẻ ảnh biên lai từ app ngân hàng sang Penny để tự xác nhận.'**
  String get paymentQrBody;

  /// Payment method: card or paper receipt
  ///
  /// In vi, this message translates to:
  /// **'Thẻ, hoá đơn giấy'**
  String get paymentCardTitle;

  /// How to record a card payment with a paper receipt
  ///
  /// In vi, this message translates to:
  /// **'Chụp hoá đơn: chụp xong chọn danh mục, ảnh được lưu kèm giao dịch.'**
  String get paymentCardBody;

  /// Payment method: Apple Pay
  ///
  /// In vi, this message translates to:
  /// **'Apple Pay'**
  String get paymentApplePayTitle;

  /// Apple Pay before the shortcut is set up
  ///
  /// In vi, this message translates to:
  /// **'Cài một lần trong app Phím tắt: mỗi lần chạm iPhone trả tiền, Penny tự mở với số tiền và nơi mua điền sẵn.'**
  String get paymentApplePayBody;

  /// Apple Pay once the shortcut has opened Penny
  ///
  /// In vi, this message translates to:
  /// **'Penny tự mở sau mỗi lần bạn chạm iPhone trả tiền ở quầy.'**
  String get paymentApplePayReady;

  /// Tag on a payment method that needs setup first
  ///
  /// In vi, this message translates to:
  /// **'Cần cài đặt'**
  String get paymentNeedsSetup;

  /// Tag on a payment method that works now (Apple Pay once its shortcut is set up)
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng'**
  String get paymentReady;

  /// Button that opens the Apple Pay shortcut guide
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get paymentSetUp;

  /// Payee card row: the receiving bank
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get confirmPayeeBank;

  /// Payee card row: the receiving account number
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản'**
  String get confirmPayeeAccount;

  /// Payee card row: the name on the receiving account
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài khoản'**
  String get confirmPayeeHolder;

  /// Payee card value when the QR leaves the holder's name out
  ///
  /// In vi, this message translates to:
  /// **'Không có trong mã'**
  String get confirmPayeeNotInCode;

  /// Payee name when the scanned code does not say who receives the money
  ///
  /// In vi, this message translates to:
  /// **'Không rõ người nhận'**
  String get confirmPayeeUnknown;

  /// Payee card value for a bank Penny cannot name
  ///
  /// In vi, this message translates to:
  /// **'Mã ngân hàng {bin}'**
  String confirmUnknownBank(String bin);

  /// Developer switch: every scan succeeds with a sample code
  ///
  /// In vi, this message translates to:
  /// **'Quét QR giả lập'**
  String get settingsMockScan;

  /// Developer switch description
  ///
  /// In vi, this message translates to:
  /// **'Mỗi lần quét đều thành công ngay với một mã mẫu, để vào màn xác nhận thanh toán. Chỉ có ở bản debug.'**
  String get settingsMockScanBody;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get permissionNotifications;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Camera'**
  String get permissionCamera;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Ảnh'**
  String get permissionPhotos;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Bật quyền {name} cho Penny'**
  String permissionTitle(String name);

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Penny cần quyền thông báo để nhắc hạn các khoản thu chi cố định và báo khi chạm ngân sách ngày. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.'**
  String get permissionNotificationsWhy;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Penny cần camera để quét mã QR thanh toán. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.'**
  String get permissionCameraWhy;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Penny cần quyền Ảnh để lưu ảnh mã QR. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.'**
  String get permissionPhotosWhy;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Chạm \"Mở Cài đặt\" bên dưới'**
  String get permissionStepOpen;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Chọn mục {name}'**
  String permissionStepPick(String name);

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Bật quyền, rồi quay lại Penny'**
  String get permissionStepTurnOn;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get permissionOpenSettings;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get permissionLater;

  /// Home screen widget: title over what is left this month
  ///
  /// In vi, this message translates to:
  /// **'Còn lại tháng này'**
  String get widgetLeftTitle;

  /// Home screen widget: button that opens the QR scanner
  ///
  /// In vi, this message translates to:
  /// **'Quét QR'**
  String get widgetScan;

  /// Home screen widget: days left in this month, today included
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} ngày'**
  String widgetDaysLeft(int count);

  /// Home screen widget: what is left shared over the days left
  ///
  /// In vi, this message translates to:
  /// **'{amount}/ngày'**
  String widgetPerDay(String amount);

  /// Home screen widget: title over the bars of the last seven days' spending
  ///
  /// In vi, this message translates to:
  /// **'7 ngày qua'**
  String get widgetWeekTitle;

  /// Home screen widget: title over the fixed items due in the next days or overdue
  ///
  /// In vi, this message translates to:
  /// **'Sắp đến hạn'**
  String get widgetDueTitle;

  /// Home screen widget: shown when no fixed item is due soon
  ///
  /// In vi, this message translates to:
  /// **'Không có khoản nào sắp đến hạn'**
  String get widgetNothingDue;

  /// Fixed bill form: error when the name is empty
  ///
  /// In vi, this message translates to:
  /// **'Cần đặt tên'**
  String get fixedBillNeedName;

  /// Fixed bill form: QR card caption when no code is set
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc. Có mã thì trả nhanh hơn.'**
  String get fixedBillQrOptional;

  /// Fixed bill form: removes the bill's QR code
  ///
  /// In vi, this message translates to:
  /// **'Bỏ mã QR'**
  String get fixedBillRemoveQr;

  /// Category colour: the dot and sheet that take any ARGB colour
  ///
  /// In vi, this message translates to:
  /// **'Màu tuỳ chọn'**
  String get catColorCustom;

  /// Custom colour: title of the hex code field
  ///
  /// In vi, this message translates to:
  /// **'Mã màu ARGB'**
  String get catColorHex;

  /// Custom colour: the hex code is incomplete
  ///
  /// In vi, this message translates to:
  /// **'Mã màu gồm 8 ký tự ARGB hoặc 6 ký tự RGB'**
  String get catColorHexInvalid;

  /// Custom colour: the alpha channel
  ///
  /// In vi, this message translates to:
  /// **'A · Độ đậm'**
  String get catColorAlpha;

  /// Custom colour: the red channel
  ///
  /// In vi, this message translates to:
  /// **'R · Đỏ'**
  String get catColorRed;

  /// Custom colour: the green channel
  ///
  /// In vi, this message translates to:
  /// **'G · Xanh lá'**
  String get catColorGreen;

  /// Custom colour: the blue channel
  ///
  /// In vi, this message translates to:
  /// **'B · Xanh dương'**
  String get catColorBlue;

  /// Add category: picks a random colour
  ///
  /// In vi, this message translates to:
  /// **'Ngẫu nhiên'**
  String get catToneRandom;

  /// Savings goal: label of the target amount
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu mỗi tháng'**
  String get savingsTargetLabel;

  /// Savings goal: amount to record
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get savingsAmountLabel;

  /// Savings goal: records a savings transaction
  ///
  /// In vi, this message translates to:
  /// **'Ghi vào'**
  String get savingsAdd;

  /// Savings goal: notice after recording
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi khoản để dành'**
  String get savingsAdded;

  /// Savings goal: reminder switch
  ///
  /// In vi, this message translates to:
  /// **'Nhắc tiết kiệm'**
  String get savingsRemind;

  /// Savings goal: reminder time row
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhắc'**
  String get savingsRemindAt;

  /// Savings goal: status with no target
  ///
  /// In vi, this message translates to:
  /// **'Nhập mục tiêu mỗi tháng để theo dõi'**
  String get savingsNoTarget;

  /// Savings goal: status when met exactly
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt mục tiêu tháng này'**
  String get savingsReached;

  /// Home row label for the savings goal
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm'**
  String get savingsHome;

  /// Savings reminder text; never shows the amount
  ///
  /// In vi, this message translates to:
  /// **'Đầu tháng rồi, nhớ để dành cho mục tiêu tiết kiệm và đầu tư nhé'**
  String get savingsNotice;

  /// Savings goal: when the reminder runs
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày đầu tháng, cho tới khi đạt các mục tiêu'**
  String savingsRemindBody(int days);

  /// Savings goal: what is left
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount} nữa là đạt mục tiêu'**
  String savingsLeft(String amount);

  /// Savings goal: how far past the target
  ///
  /// In vi, this message translates to:
  /// **'Vượt mục tiêu {amount}'**
  String savingsOver(String amount);

  /// Savings goal: title of the reminder card
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get savingsRemindTitle;

  /// Savings goal: empty list under the goal
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản tiết kiệm nào tháng này'**
  String get savingsNone;

  /// Savings goal: title of the goal card
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm tháng {month}'**
  String savingsGoalCard(int month);

  /// Savings goal screen: title of the investing card
  ///
  /// In vi, this message translates to:
  /// **'Đầu tư tháng {month}'**
  String investGoalCard(int month);

  /// Savings goal screen: empty investing list
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản đầu tư nào tháng này'**
  String get investNone;

  /// Home row label for the investing goal
  ///
  /// In vi, this message translates to:
  /// **'Đầu tư'**
  String get investHome;

  /// Savings goal screen: records an investing transaction
  ///
  /// In vi, this message translates to:
  /// **'Ghi vào'**
  String get investAdd;

  /// Savings goal screen: label over the wallet chips
  ///
  /// In vi, this message translates to:
  /// **'Nguồn tiền'**
  String get savingsSourceLabel;

  /// Settings link and screen title: every source of money
  ///
  /// In vi, this message translates to:
  /// **'Nguồn tiền'**
  String get walletsTitle;

  /// Sources screen: note under the list
  ///
  /// In vi, this message translates to:
  /// **'Thêm thẻ tín dụng để theo dõi dư nợ: chi bằng thẻ làm tăng nợ, giao dịch Trả nợ thẻ làm giảm nợ.'**
  String get walletsIntro;

  /// Button and chip that add a money source
  ///
  /// In vi, this message translates to:
  /// **'Thêm nguồn'**
  String get walletAdd;

  /// Chip that adds a credit card
  ///
  /// In vi, this message translates to:
  /// **'Thêm thẻ'**
  String get walletAddCard;

  /// Add source screen title
  ///
  /// In vi, this message translates to:
  /// **'Nguồn tiền mới'**
  String get walletAddTitle;

  /// Add source: name row
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get walletName;

  /// Add source: name hint
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Ví Zalo'**
  String get walletNameHint;

  /// Add source: name hint for a credit card
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Visa Techcombank'**
  String get walletNameHintCredit;

  /// Add source: error when the name is empty
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên cho nguồn tiền'**
  String get walletNeedName;

  /// Source type segment: an ordinary source
  ///
  /// In vi, this message translates to:
  /// **'Tiền / tài khoản'**
  String get walletKindStandard;

  /// Source type segment and label: a credit card
  ///
  /// In vi, this message translates to:
  /// **'Thẻ tín dụng'**
  String get walletKindCredit;

  /// Credit card: the debt row
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ'**
  String get walletOwed;

  /// Credit card: debt section header and add-source row
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ hiện tại'**
  String get walletOwedNow;

  /// Add source: hint under the debt row
  ///
  /// In vi, this message translates to:
  /// **'Theo sao kê hoặc app ngân hàng'**
  String get walletOwedHint;

  /// Credit card: how the debt is worked out
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ = số đã cập nhật + chi bằng thẻ − các lần trả thẻ. Sửa con số ở trên để cập nhật số dư theo sao kê.'**
  String get walletOwedExplain;

  /// Credit card: button saving the new debt
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật'**
  String get walletUpdateOwed;

  /// Notice after the debt is saved
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật dư nợ'**
  String get walletOwedSaved;

  /// Notice after a source is added
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm nguồn tiền'**
  String get walletSaved;

  /// Error when a source in use is deleted
  ///
  /// In vi, this message translates to:
  /// **'Nguồn này đã có giao dịch hoặc khoản thu chi cố định nên không xoá được'**
  String get walletInUse;

  /// Pay screen: records the payment as made without opening a bank app
  ///
  /// In vi, this message translates to:
  /// **'Đã trả'**
  String get confirmMarkPaid;

  /// Notice after Đã trả on the pay screen
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi là đã trả'**
  String get confirmMarkedPaid;

  /// Pay screen: caption under a fixed bill's amount
  ///
  /// In vi, this message translates to:
  /// **'Số tiền kỳ này, sửa nếu tháng này khác'**
  String get confirmBillAmountHint;

  /// Savings screen: title of the card that records savings
  ///
  /// In vi, this message translates to:
  /// **'Ghi khoản tiết kiệm'**
  String get savingsAddCard;

  /// Investing screen: title of the card that records an investment
  ///
  /// In vi, this message translates to:
  /// **'Ghi khoản đầu tư'**
  String get investAddCard;

  /// Manage categories: rename action
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên'**
  String get categoriesRename;

  /// Manage categories: icon and colour action
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng và màu'**
  String get categoriesLook;

  /// Manage categories: move one place earlier
  ///
  /// In vi, this message translates to:
  /// **'Chuyển lên trước'**
  String get categoriesMoveEarlier;

  /// Manage categories: move one place later
  ///
  /// In vi, this message translates to:
  /// **'Chuyển ra sau'**
  String get categoriesMoveLater;

  /// Home row value
  ///
  /// In vi, this message translates to:
  /// **'{spent} / {limit}'**
  String budgetHomeValue(String spent, String limit);

  /// Home row when off
  ///
  /// In vi, this message translates to:
  /// **'Đặt ngân sách ngày'**
  String get budgetHomeSet;

  /// Home budget row subtitle
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách ngày · còn {amount}'**
  String budgetHomeLeft(String amount);

  /// Home budget row subtitle when over
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách ngày · vượt {amount}'**
  String budgetHomeOver(String amount);

  /// Manage categories: header over hidden categories
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ ẨN'**
  String get categoriesHiddenHeader;

  /// Payment sources: how to reorder them
  ///
  /// In vi, this message translates to:
  /// **'Nhấn giữ một nguồn rồi kéo để đổi thứ tự xuất hiện.'**
  String get walletsReorderHint;

  /// Payment sources: header over the credit lines
  ///
  /// In vi, this message translates to:
  /// **'Tín dụng'**
  String get walletsCreditHeader;

  /// Recurring list, income tab: empty
  ///
  /// In vi, this message translates to:
  /// **'Lưu lương, tiền cho thuê để ghi nhanh mỗi kỳ'**
  String get fixedIncomeEmpty;

  /// Recurring list, income tab: add button and form title
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản thu cố định'**
  String get fixedIncomeAdd;

  /// Recurring form, income: deadline section header
  ///
  /// In vi, this message translates to:
  /// **'Hạn thu'**
  String get fixedIncomeDeadline;

  /// Recurring form, income: master reminder switch
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhắc thu'**
  String get fixedIncomeNotify;

  /// Recurring income row and detail: this period is recorded
  ///
  /// In vi, this message translates to:
  /// **'Đã thu kỳ này'**
  String get fixedIncomeReceivedThisPeriod;

  /// Recurring form, income: the source the money goes to
  ///
  /// In vi, this message translates to:
  /// **'Nhận vào'**
  String get fixedReceiveInto;

  /// Recurring detail, expense: records this period as paid
  ///
  /// In vi, this message translates to:
  /// **'Đã chi'**
  String get fixedMarkSpent;

  /// Recurring detail, income: records this period as received
  ///
  /// In vi, this message translates to:
  /// **'Đã thu'**
  String get fixedMarkReceived;

  /// Recurring detail: notice after Đã chi
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi khoản chi'**
  String get fixedMarkedSpent;

  /// Recurring detail: notice after Đã thu
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi khoản thu'**
  String get fixedMarkedReceived;

  /// Recurring detail: repeat row
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại'**
  String get fixedRepeat;

  /// Recurring detail: due row
  ///
  /// In vi, this message translates to:
  /// **'Hạn'**
  String get fixedDue;

  /// Recurring detail: monthly due day
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day} mỗi tháng'**
  String fixedDueMonthly(int day);

  /// Recurring detail: reminder row
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get fixedRemind;

  /// Recurring detail: reminders are off
  ///
  /// In vi, this message translates to:
  /// **'Tắt'**
  String get fixedRemindOff;

  /// Recurring row and detail: past due, not recorded yet
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {date}'**
  String fixedOverdue(String date);

  /// Recurring detail: amount card caption when it is asked each time
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền kỳ này'**
  String get fixedAmountAsk;

  /// Scan screen: opens the list of fixed expenses to pay one
  ///
  /// In vi, this message translates to:
  /// **'Chi cố định'**
  String get scanFixedExpenses;

  /// Recurring detail: amount mode row
  ///
  /// In vi, this message translates to:
  /// **'Số tiền mỗi kỳ'**
  String get fixedAmountRow;

  /// Recurring detail: which days and time the reminders come
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lúc'**
  String get fixedRemindWhen;

  /// Hint of a transaction title field
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get transactionTitleHint;

  /// Hint of a transaction description field
  ///
  /// In vi, this message translates to:
  /// **'Mô tả (không bắt buộc)'**
  String get transactionDescHint;

  /// Title of the notifications screen and label of its bell on Home
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifTitle;

  /// Empty state of the notifications screen
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get notifEmpty;

  /// Marks every notification read
  ///
  /// In vi, this message translates to:
  /// **'Đọc hết'**
  String get notifMarkAll;

  /// Spoken label of the bell badge
  ///
  /// In vi, this message translates to:
  /// **'{count} chưa đọc'**
  String notifUnreadCount(int count);

  /// Spoken label of the dot on an unread notification
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get notifUnread;

  /// Notification when an expense is recorded
  ///
  /// In vi, this message translates to:
  /// **'Đã chi: {name}'**
  String notifSpent(String name);

  /// Notification when an income is recorded
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận: {name}'**
  String notifReceived(String name);

  /// Notification when a QR payment waits for the user's answer
  ///
  /// In vi, this message translates to:
  /// **'Chờ bạn xác nhận: {name}'**
  String notifPendingNew(String name);

  /// Notification when a pending payment is confirmed
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận trả: {name}'**
  String notifPendingDone(String name);

  /// Recurring item: description field name
  ///
  /// In vi, this message translates to:
  /// **'Mô tả'**
  String get fixedDescription;

  /// Recurring item: placeholder of the optional description
  ///
  /// In vi, this message translates to:
  /// **'Mô tả (không bắt buộc)'**
  String get fixedDescriptionHint;

  /// Header above the title and description card
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề và mô tả'**
  String get transactionTextHeader;

  /// Header above the category, source and time card
  ///
  /// In vi, this message translates to:
  /// **'Thông tin'**
  String get transactionInfoHeader;

  /// Wallet screen: header above the card with the wallet's name and kind
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get walletCardHeader;

  /// Savings screen: bottom action that opens the sheet to record into savings
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiết kiệm'**
  String get savingsAddAction;

  /// Investing screen: bottom action that opens the sheet to record into investing
  ///
  /// In vi, this message translates to:
  /// **'Thêm đầu tư'**
  String get investAddAction;

  /// Recurring bill row: status pill while this period is not paid yet
  ///
  /// In vi, this message translates to:
  /// **'Chưa trả'**
  String get fixedBillUnpaid;

  /// Recurring income row: status pill while this period is not received yet
  ///
  /// In vi, this message translates to:
  /// **'Chưa thu'**
  String get fixedIncomeUnreceived;

  /// Recurring item row: status pill once the due date has passed unpaid; the date is shown beside the source
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get fixedOverdueStatus;

  /// Transaction detail: the time-of-day row, under the date row
  ///
  /// In vi, this message translates to:
  /// **'Giờ'**
  String get detailTime;

  /// Sources switch: cash, e-wallets, added sources and bank accounts
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get walletsTabAccounts;

  /// Sources switch: credit cards
  ///
  /// In vi, this message translates to:
  /// **'Tín dụng'**
  String get walletsTabCredit;

  /// Sources screen: card of sources left out of the pickers
  ///
  /// In vi, this message translates to:
  /// **'Đang ẩn'**
  String get walletsHiddenHeader;

  /// Sources screen: note on hidden sources
  ///
  /// In vi, this message translates to:
  /// **'Nguồn đang ẩn không hiện khi chọn nguồn, bấm biểu tượng mắt để hiện lại.'**
  String get walletsHiddenHint;

  /// Sources list: empty bank tab
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nguồn nào đang hiện.'**
  String get walletsNoneShown;

  /// Sources list: empty credit tab
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thẻ nào đang hiện.'**
  String get walletsNoCardShown;

  /// Sources screen: eye button on a hidden source
  ///
  /// In vi, this message translates to:
  /// **'Hiện nguồn này'**
  String get walletShow;

  /// Source page: label of the switch that keeps it in the pickers, while on
  ///
  /// In vi, this message translates to:
  /// **'Hiện'**
  String get walletShownInPickers;

  /// Source page: label of the same switch while off (the source is left out of the pickers)
  ///
  /// In vi, this message translates to:
  /// **'Ẩn'**
  String get walletHiddenInPickers;

  /// Source page: switch that makes it the source picked first when recording; also its tag on the Sources list
  ///
  /// In vi, this message translates to:
  /// **'Mặc định'**
  String get walletDefault;

  /// Sources screen: info sheet line on how to set the default source
  ///
  /// In vi, this message translates to:
  /// **'Bật Mặc định trong trang của một nguồn để nguồn đó được chọn sẵn khi ghi giao dịch.'**
  String get walletsDefaultHint;

  /// Sources list: Tài khoản tab card title
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt, ví & ngân hàng'**
  String get walletsAccountsHeader;

  /// Title of a card holding the main fields of an item
  ///
  /// In vi, this message translates to:
  /// **'Thông tin'**
  String get cardDetails;

  /// Title of the stats chart card
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ'**
  String get statsChartTitle;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Nhà hàng'**
  String get seedCategoryRestaurant;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Đi chợ'**
  String get seedCategoryGrocery;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Đặt đồ ăn'**
  String get seedCategoryDelivery;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Ăn vặt'**
  String get seedCategorySnack;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Trà sữa'**
  String get seedCategoryTea;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Bia rượu'**
  String get seedCategoryBeer;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Xăng xe'**
  String get seedCategoryFuel;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Gửi xe'**
  String get seedCategoryParking;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Taxi'**
  String get seedCategoryTaxi;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Xe buýt'**
  String get seedCategoryBus;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Bảo dưỡng xe'**
  String get seedCategoryCarCare;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Phí cầu đường'**
  String get seedCategoryToll;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Quần áo'**
  String get seedCategoryClothes;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Mỹ phẩm'**
  String get seedCategoryCosmetics;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Cắt tóc'**
  String get seedCategoryHaircut;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Đồ điện tử'**
  String get seedCategoryElectronics;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Nội thất'**
  String get seedCategoryFurniture;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Đồ gia dụng'**
  String get seedCategoryHousehold;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Tiền thuê nhà'**
  String get seedCategoryRent;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Điện'**
  String get seedCategoryElectric;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Nước'**
  String get seedCategoryWater;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Gas'**
  String get seedCategoryGas;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Internet'**
  String get seedCategoryInternet;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại'**
  String get seedCategoryPhone;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Sửa chữa'**
  String get seedCategoryRepair;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Giặt ủi'**
  String get seedCategoryLaundry;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Thuốc men'**
  String get seedCategoryMedicine;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Khám bệnh'**
  String get seedCategoryHospital;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Nha khoa'**
  String get seedCategoryDentist;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Bảo hiểm'**
  String get seedCategoryInsurance;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Phim ảnh'**
  String get seedCategoryMovie;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Âm nhạc'**
  String get seedCategoryMusic;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Game'**
  String get seedCategoryGame;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Sách'**
  String get seedCategoryBook;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Karaoke'**
  String get seedCategoryKaraoke;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Tiệc tùng'**
  String get seedCategoryParty;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Khách sạn'**
  String get seedCategoryHotel;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký dịch vụ'**
  String get seedCategorySubscription;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Hoa'**
  String get seedCategoryFlower;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Em bé'**
  String get seedCategoryBaby;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Biếu bố mẹ'**
  String get seedCategoryParents;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Từ thiện'**
  String get seedCategoryCharity;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Lễ chùa'**
  String get seedCategoryTemple;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Khoá học'**
  String get seedCategoryCourse;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Văn phòng phẩm'**
  String get seedCategoryStationery;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Thuế'**
  String get seedCategoryTax;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Trả nợ'**
  String get seedCategoryLoan;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Phí ngân hàng'**
  String get seedCategoryFee;

  /// Seeded expense category
  ///
  /// In vi, this message translates to:
  /// **'Tiền phạt'**
  String get seedCategoryFine;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Lãi tiết kiệm'**
  String get seedIncomeInterest;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Cổ tức'**
  String get seedIncomeDividend;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Lãi đầu tư'**
  String get seedIncomeInvest;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Kinh doanh'**
  String get seedIncomeBusiness;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Cho thuê'**
  String get seedIncomeRent;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Công việc phụ'**
  String get seedIncomeSideJob;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Làm thêm giờ'**
  String get seedIncomeOvertime;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Hoa hồng'**
  String get seedIncomeCommission;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Tiền tip'**
  String get seedIncomeTip;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Dạy thêm'**
  String get seedIncomeTeaching;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Làm nội dung'**
  String get seedIncomeContent;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Bản quyền'**
  String get seedIncomeRoyalty;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Trợ cấp'**
  String get seedIncomeAllowance;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Lương hưu'**
  String get seedIncomePension;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Học bổng'**
  String get seedIncomeScholarship;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Gia đình cho'**
  String get seedIncomeFamily;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Được tặng'**
  String get seedIncomeGift;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Trúng thưởng'**
  String get seedIncomePrize;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền'**
  String get seedIncomeRefund;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền thẻ'**
  String get seedIncomeCashback;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Thu nợ'**
  String get seedIncomeDebtBack;

  /// Seeded income category
  ///
  /// In vi, this message translates to:
  /// **'Tiền số'**
  String get seedIncomeCrypto;

  /// Add category: title over the ready-made names
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý'**
  String get catSuggestions;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Ăn sáng'**
  String get catSuggestBreakfast;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Ăn trưa'**
  String get catSuggestLunch;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Ăn tối'**
  String get catSuggestDinner;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Trái cây'**
  String get catSuggestFruit;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Rau củ'**
  String get catSuggestVegetable;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bánh kẹo'**
  String get catSuggestCake;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Kem'**
  String get catSuggestIceCream;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thuốc lá'**
  String get catSuggestSmoking;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Vé máy bay'**
  String get catSuggestFlight;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Vé tàu'**
  String get catSuggestTrain;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thuê xe'**
  String get catSuggestCarRental;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Rửa xe'**
  String get catSuggestCarWash;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Xe máy'**
  String get catSuggestBicycle;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Giày dép'**
  String get catSuggestShoes;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Túi xách'**
  String get catSuggestBag;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Trang sức'**
  String get catSuggestJewelry;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Đồng hồ'**
  String get catSuggestWatch;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Đồ chơi'**
  String get catSuggestToy;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get catSuggestTuition;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Ngoại ngữ'**
  String get catSuggestLanguage;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phòng gym'**
  String get catSuggestGym;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bơi lội'**
  String get catSuggestSwim;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Yoga'**
  String get catSuggestYoga;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Đá bóng'**
  String get catSuggestFootball;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Massage'**
  String get catSuggestMassage;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Làm móng'**
  String get catSuggestNails;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thực phẩm chức năng'**
  String get catSuggestVitamin;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thú y'**
  String get catSuggestVet;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thức ăn thú cưng'**
  String get catSuggestPetFood;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Giúp việc'**
  String get catSuggestHousekeeper;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phí chung cư'**
  String get catSuggestBuilding;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Truyền hình'**
  String get catSuggestTelevision;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Cây cảnh'**
  String get catSuggestGarden;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Máy ảnh'**
  String get catSuggestCamera;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phụ kiện công nghệ'**
  String get catSuggestHeadphones;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ đám mây'**
  String get catSuggestCloud;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phần mềm'**
  String get catSuggestSoftware;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Xem ca nhạc'**
  String get catSuggestConcert;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Xem kịch'**
  String get catSuggestTheater;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Sinh nhật'**
  String get catSuggestBirthday;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Đám cưới'**
  String get catSuggestWedding;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Lì xì'**
  String get catSuggestLuckyMoney;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Quà lưu niệm'**
  String get catSuggestSouvenir;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phí giao hàng'**
  String get catSuggestShipping;

  /// A ready-made expense category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'In ấn'**
  String get catSuggestPrinting;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bán hàng online'**
  String get catSuggestIncomeOnlineShop;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thưởng Tết'**
  String get catSuggestIncomeTetBonus;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thưởng dự án'**
  String get catSuggestIncomeProjectBonus;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Tiền lì xì'**
  String get catSuggestIncomeLuckyMoneyIn;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp ăn trưa'**
  String get catSuggestIncomeMealAllowance;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp đi lại'**
  String get catSuggestIncomeTravelAllowance;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Tư vấn'**
  String get catSuggestIncomeConsulting;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Thiết kế'**
  String get catSuggestIncomeDesign;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Lập trình'**
  String get catSuggestIncomeCoding;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Viết lách'**
  String get catSuggestIncomeWriting;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Dịch thuật'**
  String get catSuggestIncomeTranslation;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get catSuggestIncomePhotography;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Chạy xe'**
  String get catSuggestIncomeDriving;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Giao hàng'**
  String get catSuggestIncomeCourier;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Cho thuê phòng'**
  String get catSuggestIncomeRoomRent;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bán đồ cũ'**
  String get catSuggestIncomeSecondHand;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thuế'**
  String get catSuggestIncomeTaxRefund;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bảo hiểm chi trả'**
  String get catSuggestIncomeClaim;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bồi thường'**
  String get catSuggestIncomeCompensation;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Tiếp thị liên kết'**
  String get catSuggestIncomeAffiliate;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Quảng cáo'**
  String get catSuggestIncomeAds;

  /// A ready-made income category name on Add category
  ///
  /// In vi, this message translates to:
  /// **'Bán vàng'**
  String get catSuggestIncomeGoldSale;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get seedCategoryFood;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển'**
  String get seedCategoryTransport;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get seedCategoryShopping;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Nhà cửa'**
  String get seedCategoryHousing;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get seedCategoryBills;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Du lịch'**
  String get seedCategoryTravel;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Giải trí'**
  String get seedCategoryEntertainment;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Hẹn hò'**
  String get seedCategoryDating;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get seedCategoryEducation;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Hiếu hỉ'**
  String get seedCategoryGifts;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Sức khoẻ'**
  String get seedCategoryHealth;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Thể thao'**
  String get seedCategorySport;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm'**
  String get seedCategorySavings;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Đầu tư'**
  String get seedCategoryInvest;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ'**
  String get seedCategoryOther;

  /// The catch-all name seeded before v23, renamed on upgrade unless the user changed it
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get seedCategoryOtherOld;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get seedCategorySalary;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Thưởng'**
  String get seedCategoryBonus;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Bán đồ'**
  String get seedCategorySelling;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Freelancer'**
  String get seedCategoryFreelance;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ'**
  String get seedCategoryOtherIncome;

  /// The seeded fixed income
  ///
  /// In vi, this message translates to:
  /// **'Tiền lương'**
  String get seedBillSalary;

  /// The seeded fixed expense for rent
  ///
  /// In vi, this message translates to:
  /// **'Tiền nhà trọ'**
  String get seedBillRent;

  /// The seeded fixed expense for the rented room's power and water
  ///
  /// In vi, this message translates to:
  /// **'Tiền điện nước nhà trọ'**
  String get seedBillRentUtilities;

  /// The seeded cash source
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get seedWalletCash;

  /// The seeded MoMo credit line
  ///
  /// In vi, this message translates to:
  /// **'MoMo Ví Trả Sau'**
  String get seedWalletMomoLater;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Phở bò'**
  String get demoPho;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Cơm trưa'**
  String get demoLunch;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get demoCoffee;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Đổ xăng'**
  String get demoFuel;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Siêu thị'**
  String get demoSupermarket;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Xem phim'**
  String get demoMovie;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Nhà thuốc'**
  String get demoPharmacy;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Tiền nhà'**
  String get demoRent;

  /// A sample transaction title in demo data
  ///
  /// In vi, this message translates to:
  /// **'Tiền điện'**
  String get demoPower;

  /// The merchant in the sample Apple Pay payment
  ///
  /// In vi, this message translates to:
  /// **'Siêu thị'**
  String get applePaySampleMerchant;

  /// Title of the card with the fixed income and expense totals
  ///
  /// In vi, this message translates to:
  /// **'Tổng mỗi kỳ'**
  String get fixedTotalsTitle;

  /// Label of the total of every fixed income with a known amount
  ///
  /// In vi, this message translates to:
  /// **'Thu cố định'**
  String get fixedTotalIncome;

  /// Label of the total of every fixed expense with a known amount
  ///
  /// In vi, this message translates to:
  /// **'Chi cố định'**
  String get fixedTotalExpense;

  /// Label of fixed income minus fixed expenses: what is left each period
  ///
  /// In vi, this message translates to:
  /// **'Khả dụng'**
  String get fixedTotalAvailable;

  /// Caption under the fixed totals
  ///
  /// In vi, this message translates to:
  /// **'Không tính khoản hỏi mỗi lần'**
  String get fixedTotalsNote;

  /// Row label: the app or platform a transaction was made on (Shopee, Grab...)
  ///
  /// In vi, this message translates to:
  /// **'Nền tảng'**
  String get detailPlatform;

  /// The platform choice meaning no platform
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get platformNone;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'AI'**
  String get seedCategoryAi;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get seedCategoryCoffee;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Làm đẹp'**
  String get seedCategoryBeauty;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Thú cưng'**
  String get seedCategoryPets;

  /// A default category name, stored when the app seeds its data
  ///
  /// In vi, this message translates to:
  /// **'Con cái'**
  String get seedCategoryKids;

  /// The one button that sets up Apple Pay logging
  ///
  /// In vi, this message translates to:
  /// **'Tạo ngay'**
  String get applePaySetup;

  /// Button on a fixed item's detail that takes back the last period marked paid or received
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get fixedUndoPaid;

  /// Notice after undoing a fixed expense's paid period
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác, kỳ này chưa chi'**
  String get fixedUndonePaid;

  /// Notice after undoing a fixed income's received period
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác, kỳ này chưa thu'**
  String get fixedUndoneReceived;

  /// Title of the card listing fixed expenses
  ///
  /// In vi, this message translates to:
  /// **'Khoản chi cố định'**
  String get fixedExpenseListTitle;

  /// Title of the card listing fixed incomes
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu cố định'**
  String get fixedIncomeListTitle;

  /// Fixed items list: how to reorder them
  ///
  /// In vi, this message translates to:
  /// **'Nhấn giữ một khoản rồi kéo để đổi thứ tự. Khoản mới thêm nằm cuối danh sách.'**
  String get fixedReorderHint;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Khi dùng 50%'**
  String get budgetAlert50;

  /// Daily nudges to write down spending: settings row and screen title
  ///
  /// In vi, this message translates to:
  /// **'Nhắc ghi chi tiêu'**
  String get logRemindTitle;

  /// Sheet explaining the daily nudges
  ///
  /// In vi, this message translates to:
  /// **'Penny nhắc bạn ghi chi tiêu mỗi ngày vào các giờ bạn chọn, kể cả khi bạn không mở ứng dụng.\n\nChạm vào thông báo để mở ngay màn thêm giao dịch.\n\nCác lời nhắc này không nằm trong màn Thông báo.'**
  String get logRemindInfo;

  /// Master switch of the daily nudges
  ///
  /// In vi, this message translates to:
  /// **'Nhắc mỗi ngày'**
  String get logRemindOn;

  /// Header over the three nudges
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhắc'**
  String get logRemindTimes;

  /// Part of the day
  ///
  /// In vi, this message translates to:
  /// **'Buổi sáng'**
  String get logRemindMorning;

  /// Part of the day
  ///
  /// In vi, this message translates to:
  /// **'Buổi trưa'**
  String get logRemindNoon;

  /// Part of the day
  ///
  /// In vi, this message translates to:
  /// **'Chiều tối'**
  String get logRemindEvening;

  /// Notification body, morning
  ///
  /// In vi, this message translates to:
  /// **'Sáng nay bạn đã mua gì chưa? Ghi lại chỉ mất vài giây.'**
  String get logNoticeMorning;

  /// Notification body, midday
  ///
  /// In vi, this message translates to:
  /// **'Ăn trưa xong rồi? Ghi luôn khoản vừa chi nhé.'**
  String get logNoticeNoon;

  /// Notification body, evening
  ///
  /// In vi, this message translates to:
  /// **'Đi chợ, mua sắm xong rồi? Ghi lại các khoản chi hôm nay nhé.'**
  String get logNoticeEvening;

  /// Section of the everyday categories
  ///
  /// In vi, this message translates to:
  /// **'Chính'**
  String get categoriesMain;

  /// Section of the less used categories
  ///
  /// In vi, this message translates to:
  /// **'Phụ'**
  String get categoriesSecondary;

  /// Moves a category to the Main section
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang Chính'**
  String get categoriesToMain;

  /// Moves a category to the Secondary section
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang Phụ'**
  String get categoriesToSecondary;

  /// Sheet shown before the bank app opens
  ///
  /// In vi, this message translates to:
  /// **'Mã QR đã lưu vào Ảnh'**
  String get bankHandoffTitle;

  /// Bank app hand-off
  ///
  /// In vi, this message translates to:
  /// **'Bấm Mở {bank} bên dưới.'**
  String bankHandoffStep1(String bank);

  /// Bank app hand-off
  ///
  /// In vi, this message translates to:
  /// **'Trong {bank}, chọn Quét QR rồi chọn ảnh từ thư viện.'**
  String bankHandoffStep2(String bank);

  /// Last step, when the code carries the amount
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh mới nhất. Người nhận, số tiền và nội dung sẽ tự điền.'**
  String get bankHandoffStep3;

  /// Last step, when the code has no amount
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh mới nhất, rồi dán số tiền đã chép.'**
  String get bankHandoffStep3Paste;

  /// Bank app hand-off
  ///
  /// In vi, this message translates to:
  /// **'Mở {bank}'**
  String bankHandoffOpen(String bank);

  /// Apple Pay setup on iOS 27 and later, step 1
  ///
  /// In vi, this message translates to:
  /// **'Bấm Tạo ngay bên dưới. Nếu thấy nút Sửa ở góc trên, bấm vào đó.'**
  String get applePayNewStep1;

  /// Apple Pay setup on iOS 27 and later, step 2
  ///
  /// In vi, this message translates to:
  /// **'Chọn Tự động hóa, kéo xuống rồi chọn Ví.'**
  String get applePayNewStep2;

  /// Apple Pay setup on iOS 27 and later, step 3
  ///
  /// In vi, this message translates to:
  /// **'Ở ô tìm kiếm bên dưới, tìm Penny rồi chọn Ghi vào Penny.'**
  String get applePayNewStep3;

  /// Apple Pay setup on iOS 27 and later, step 4
  ///
  /// In vi, this message translates to:
  /// **'Chạm ô Số tiền, bấm Chọn biến, chọn Giao dịch, chạm lại Giao dịch rồi chọn số tiền (Amount). Làm tương tự với ô Nơi mua, chọn Điểm bán hàng.'**
  String get applePayNewStep4;

  /// Apple Pay setup on iOS 27 and later, step 5
  ///
  /// In vi, this message translates to:
  /// **'Bấm nút quay lại để lưu. Lần trả tiền tiếp theo, Penny sẽ tự mở.'**
  String get applePayNewStep5;

  /// Row and sheet title: where a transaction was made
  ///
  /// In vi, this message translates to:
  /// **'Vị trí'**
  String get detailPlace;

  /// Location row value when there is none
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get placeNone;

  /// Placeholder of the location field
  ///
  /// In vi, this message translates to:
  /// **'Tên quán, địa chỉ'**
  String get placeHint;

  /// Button in the location sheet
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí hiện tại'**
  String get placeUseCurrent;

  /// The location button while it works
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy vị trí'**
  String get placeLocating;

  /// Button in the location sheet when the place has coordinates
  ///
  /// In vi, this message translates to:
  /// **'Mở bản đồ'**
  String get placeOpenMap;

  /// Notice when the phone gives no location
  ///
  /// In vi, this message translates to:
  /// **'Chưa lấy được vị trí. Bạn có thể nhập tên địa điểm.'**
  String get placeFailed;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Vị trí'**
  String get permissionLocation;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Penny cần vị trí để tự ghi nơi bạn chi tiêu khi bạn tạo giao dịch. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.'**
  String get permissionLocationWhy;

  /// Sign-in screen: over the whole screen while it signs in and syncs the first time
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng nhập…'**
  String get signInRunning;

  /// Sign-in screen: first benefit
  ///
  /// In vi, this message translates to:
  /// **'Bản sao trên đám mây'**
  String get signInCloudTitle;

  /// Sign-in screen: first benefit
  ///
  /// In vi, this message translates to:
  /// **'Tự đồng bộ 6 tiếng một lần. Mất máy vẫn còn dữ liệu.'**
  String get signInCloudBody;

  /// Sign-in screen: second benefit
  ///
  /// In vi, this message translates to:
  /// **'Dùng trên nhiều máy'**
  String get signInDevicesTitle;

  /// Sign-in screen: second benefit
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập cùng tài khoản trên máy khác để thấy đủ dữ liệu.'**
  String get signInDevicesBody;

  /// Sign-in screen: third benefit
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu vẫn nằm trên máy'**
  String get signInLocalTitle;

  /// Sign-in screen: third benefit
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất không xoá gì trên máy này.'**
  String get signInLocalBody;

  /// Sign-in screen: caption under the buttons
  ///
  /// In vi, this message translates to:
  /// **'Không đăng nhập vẫn dùng Penny bình thường.'**
  String get signInOptional;

  /// Quick note: screen title and the bar's centre button
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh'**
  String get quickNoteTitle;

  /// Quick note: removes the chat history, button and dialog title
  ///
  /// In vi, this message translates to:
  /// **'Xoá lịch sử'**
  String get quickNoteClear;

  /// Quick note: confirmation before the chat history is removed
  ///
  /// In vi, this message translates to:
  /// **'Mọi tin nhắn trong đoạn chat này sẽ bị xoá. Giao dịch đã lưu vẫn giữ nguyên.'**
  String get quickNoteClearBody;

  /// Quick note: explanation behind the info button
  ///
  /// In vi, this message translates to:
  /// **'Viết một câu như “cà phê 45k” hay “hôm qua grab 60k, ăn trưa 50k”. Penny đọc ra số tiền, ngày và danh mục, rồi mở ra để bạn sửa tiêu đề, danh mục và nguồn tiền.\n\nChỉ khi bạn bấm Lưu thì giao dịch mới được ghi. Câu bạn viết được giữ trong đoạn chat trên máy này, và được đồng bộ lên đám mây khi bạn đã đăng nhập, cho đến khi bạn xoá.\n\nBấm nút micrô để nói thay vì gõ. Máy tự nhận giọng nói khi có thể; nếu không, âm thanh được gửi cho Apple hoặc Google để nhận giúp. Penny không lưu âm thanh.\n\nCâu nào máy không tự đọc được thì có thể được gửi cho Gemini của Google; tắt trong Cài đặt → Dữ liệu.'**
  String get quickNoteInfo;

  /// Quick note: placeholder of the input
  ///
  /// In vi, this message translates to:
  /// **'Cà phê 45k'**
  String get quickNoteHint;

  /// Quick note: title before the first sentence
  ///
  /// In vi, this message translates to:
  /// **'Viết một câu, Penny điền giúp'**
  String get quickNoteEmptyTitle;

  /// Quick note: text before the first sentence
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem lại rồi mới lưu.'**
  String get quickNoteEmptyBody;

  /// Quick note: first example, sent as written on tap
  ///
  /// In vi, this message translates to:
  /// **'Phở 45k'**
  String get quickNoteExampleOne;

  /// Quick note: second example
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua grab 60k'**
  String get quickNoteExampleTwo;

  /// Quick note: third example
  ///
  /// In vi, this message translates to:
  /// **'Lương 20tr'**
  String get quickNoteExampleThree;

  /// Quick note: send button
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get quickNoteSend;

  /// Quick note: microphone button in the input
  ///
  /// In vi, this message translates to:
  /// **'Nói'**
  String get quickNoteSpeak;

  /// Quick note: the X beside the sound wave, for screen readers
  ///
  /// In vi, this message translates to:
  /// **'Huỷ, bỏ phần vừa nói'**
  String get quickNoteCancelSpeaking;

  /// Quick note: button that ends listening
  ///
  /// In vi, this message translates to:
  /// **'Dừng nghe'**
  String get quickNoteStopSpeaking;

  /// Quick note: placeholder while listening
  ///
  /// In vi, this message translates to:
  /// **'Đang nghe…'**
  String get quickNoteListening;

  /// Quick note: notice when nothing was said
  ///
  /// In vi, this message translates to:
  /// **'Penny chưa nghe thấy gì'**
  String get quickNoteHeardNothing;

  /// Quick note: notice when the phone could not listen
  ///
  /// In vi, this message translates to:
  /// **'Chưa nghe được. Thử lại hoặc gõ tay nhé.'**
  String get quickNoteVoiceFailed;

  /// Permission guide sheet; the names used in iOS Settings
  ///
  /// In vi, this message translates to:
  /// **'Micrô và Nhận dạng lời nói'**
  String get permissionVoice;

  /// Permission guide sheet
  ///
  /// In vi, this message translates to:
  /// **'Penny cần hai quyền này để đổi câu bạn đọc thành chữ ở Ghi nhanh. Bạn đã tắt quyền, nên chỉ bật lại được trong Cài đặt.'**
  String get permissionVoiceWhy;

  /// Quick note: the reply to a sentence with no amount in it
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ. Bạn viết kèm số tiền nhé, ví dụ “cà phê 45k”.'**
  String get quickNoteUnclear;

  /// Quick note: while a sentence is read
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc…'**
  String get quickNoteReading;

  /// Quick note: a card that was saved
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get quickNoteSaved;

  /// Quick note: title of the sheet to check and edit what was read
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra giao dịch'**
  String get quickNoteCheckTitle;

  /// Button in that sheet: opens the full add screen
  ///
  /// In vi, this message translates to:
  /// **'Thêm chi tiết'**
  String get quickNoteMore;

  /// Quick note: opens the saved transaction
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get quickNoteOpen;

  /// Quick note: small mark on a card Gemini read, and in the title's place while Gemini is on
  ///
  /// In vi, this message translates to:
  /// **'Penny AI'**
  String get quickNoteAiTag;

  /// Camera, Bill mode: while the bill is read
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc hoá đơn…'**
  String get scanBillReading;

  /// Add screen: notice when a bill had nothing readable
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được hoá đơn. Bạn nhập tay nhé.'**
  String get scanBillNothing;

  /// Settings, Data: switch for sending sentences and bills to Gemini
  ///
  /// In vi, this message translates to:
  /// **'Nhờ Gemini đọc giúp'**
  String get settingsAi;

  /// Settings explanation: what goes to Google
  ///
  /// In vi, this message translates to:
  /// **'Khi máy không tự đọc được, Penny có thể hỏi Gemini của Google.\n\nGửi đi: câu bạn viết hoặc tên giao dịch, ngày hôm nay và tên các danh mục. Khi quét hoá đơn thì gửi cả ảnh hoá đơn.\n\nKhông gửi: các giao dịch đã lưu, số dư và tài khoản.\n\nPenny dùng gói miễn phí, nên Google có thể dùng nội dung này để cải thiện sản phẩm và có thể có người đọc. Đừng gửi thông tin riêng tư. Google yêu cầu người dùng từ 18 tuổi.\n\nTắt đi thì Penny vẫn đọc ngay trên máy.'**
  String get settingsAiInfo;

  /// Onboarding page 1 on Android, which has no Apple Pay hand-over
  ///
  /// In vi, this message translates to:
  /// **'Nhập tay, hoặc viết một câu như “cà phê 45k” để Penny tự điền.'**
  String get onboardingRecordBodyAndroid;

  /// Settings switch for the app lock, on Android
  ///
  /// In vi, this message translates to:
  /// **'Khoá bằng vân tay hoặc mã PIN'**
  String get settingsBiometricAndroid;

  /// Under the export button on Android
  ///
  /// In vi, this message translates to:
  /// **'Chọn nơi lưu hoặc gửi: Drive, Gmail, Zalo…'**
  String get exportWhereHintAndroid;

  /// Permission guide, step 2 on Android: Settings keeps them one level down
  ///
  /// In vi, this message translates to:
  /// **'Chọn Quyền, rồi chọn {name}'**
  String permissionStepPickAndroid(String name);

  /// Permission guide, step 3 on Android
  ///
  /// In vi, this message translates to:
  /// **'Chọn Cho phép, rồi quay lại Penny'**
  String get permissionStepTurnOnAndroid;

  /// Account card on Android: the unlock ran out
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận vân tay để đồng bộ tiếp'**
  String get syncNeedsUnlockAndroid;

  /// Permission guide sheet on Android; the name used in its Settings
  ///
  /// In vi, this message translates to:
  /// **'Micrô'**
  String get permissionVoiceAndroid;

  /// Permission guide sheet on Android
  ///
  /// In vi, this message translates to:
  /// **'Penny cần quyền này để đổi câu bạn đọc thành chữ ở Ghi nhanh. Bạn đã tắt quyền, nên chỉ bật lại được trong Cài đặt.'**
  String get permissionVoiceWhyAndroid;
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
