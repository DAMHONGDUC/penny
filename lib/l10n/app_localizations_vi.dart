// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Penny';

  @override
  String get commonCancel => 'Huỷ';

  @override
  String get commonClose => 'Đóng';

  @override
  String get infoButtonLabel => 'Xem giải thích';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonFailed => 'Chưa xong. Thử lại.';

  @override
  String get currencySuffix => 'đ';

  @override
  String get storageSignInTitle => 'Đăng nhập để đồng bộ';

  @override
  String get storageSignInApple => 'Tiếp tục với Apple';

  @override
  String get storageSignInGoogle => 'Tiếp tục với Google';

  @override
  String get lockTitle => 'Sổ chi tiêu\nđang được khoá';

  @override
  String get lockUnlock => 'Mở khoá';

  @override
  String get lockReason => 'Mở khoá Penny';

  @override
  String get lockFailed => 'Chưa mở được. Thử lại.';

  @override
  String homeMonth(int month) {
    return 'Tháng $month';
  }

  @override
  String get homePreviousMonth => 'Tháng trước';

  @override
  String get homeNextMonth => 'Tháng sau';

  @override
  String get homeRemaining => 'Còn lại tháng này';

  @override
  String get homeIncome => 'Thu';

  @override
  String get homeSpent => 'Chi';

  @override
  String get homeSaved => 'Tiết kiệm';

  @override
  String get homeInvested => 'Đầu tư';

  @override
  String get homeRecent => 'Giao dịch';

  @override
  String get homeEmptyTitle => 'Chưa có giao dịch nào';

  @override
  String get homeEmptyBody => 'Bấm + để ghi khoản chi đầu tiên của tháng.';

  @override
  String get homeDeleted => 'Đã xoá giao dịch';

  @override
  String get navHome => 'Tổng quan';

  @override
  String get navAdd => 'Thêm giao dịch';

  @override
  String get navStats => 'Thống kê';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get addExpense => 'Chi';

  @override
  String get addIncome => 'Thu';

  @override
  String get addAmountLabel => 'Số tiền';

  @override
  String get addAmountMissing => 'Nhập số tiền';

  @override
  String get addCategoryMissing => 'Chọn một danh mục';

  @override
  String get addNewCategory => 'Thêm';

  @override
  String get addWallet => 'Nguồn tiền';

  @override
  String get addDate => 'Ngày';

  @override
  String get addToday => 'Hôm nay';

  @override
  String get addNote => 'Mô tả';

  @override
  String get addNoteHint => 'Không bắt buộc';

  @override
  String get addSave => 'Lưu';

  @override
  String get addSaveFailed => 'Chưa lưu được. Thử lại.';

  @override
  String get catTitle => 'Thêm danh mục';

  @override
  String get catNameLabel => 'Tên danh mục';

  @override
  String get catNameHint => 'Ví dụ: Du lịch';

  @override
  String get catNameMissing => 'Nhập tên danh mục';

  @override
  String catIconLabel(int index) {
    return 'Biểu tượng $index';
  }

  @override
  String get catToneHeader => 'Màu';

  @override
  String catToneLabel(int index) {
    return 'Màu $index';
  }

  @override
  String get catScopeHeader => 'Áp dụng';

  @override
  String get catScopeLater => 'Tháng này và các tháng sau';

  @override
  String get catScopeLaterBody => 'Tháng mới vẫn có danh mục này';

  @override
  String get catScopeDefault => 'Mặc định';

  @override
  String catScopeOnly(int month) {
    return 'Chỉ tháng $month';
  }

  @override
  String get catScopeOnlyBody => 'Sang tháng sau sẽ không còn';

  @override
  String get catBudget => 'Tính vào ngân sách ngày';

  @override
  String get catBudgetBody => 'Tắt cho khoản lớn, không thường xuyên';

  @override
  String get catAdd => 'Thêm danh mục';

  @override
  String get catAddFailed => 'Chưa thêm được. Thử lại.';

  @override
  String get statsSpent => 'Đã chi';

  @override
  String get statsEmpty => 'Chưa có khoản chi nào trong tháng này';

  @override
  String statsChartSummary(String summary) {
    return 'Chi tiêu theo danh mục: $summary';
  }

  @override
  String statsPercent(int percent) {
    return '$percent%';
  }

  @override
  String get settingsPreferences => 'Tuỳ chỉnh';

  @override
  String get settingsDeveloper => 'Developer options';

  @override
  String get settingsBiometric => 'Face ID / vân tay';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get themeSystem => 'Tự động';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get settingsDeleteAll => 'Xoá toàn bộ dữ liệu trên máy';

  @override
  String get notifyOn => 'Thông báo đang bật';

  @override
  String get notifyOff => 'Thông báo đang tắt';

  @override
  String settingsVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get deleteAllTitle => 'Xoá toàn bộ dữ liệu?';

  @override
  String get deleteAllBody =>
      'Mọi giao dịch và đoạn chat ghi nhanh trên máy này sẽ mất và không khôi phục được, trừ khi bạn đã đồng bộ lên đám mây.';

  @override
  String get deleteAllConfirm => 'Xoá hết';

  @override
  String get deleteAllDone => 'Đã xoá toàn bộ dữ liệu';

  @override
  String get settingsAccount => 'Tài khoản';

  @override
  String get settingsDeleteAccount => 'Xoá tài khoản';

  @override
  String get deleteAccountTitle => 'Xoá tài khoản?';

  @override
  String get deleteAccountBody =>
      'Tài khoản, mọi dữ liệu trên cloud và đoạn chat ghi nhanh sẽ bị xoá vĩnh viễn. Bạn cần đăng nhập lại một lần để xác nhận.';

  @override
  String get deleteAccountConfirm => 'Xoá vĩnh viễn';

  @override
  String get deleteAccountDone => 'Đã xoá tài khoản';

  @override
  String get deleteAccountWrong => 'Hãy đăng nhập đúng tài khoản cần xoá.';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsNoticeSound => 'Âm thông báo';

  @override
  String get noticeSoundAir => 'Nhẹ';

  @override
  String get noticeSoundDrop => 'Giọt nước';

  @override
  String get noticeSoundChime => 'Chuông nhỏ';

  @override
  String get noticeSoundOff => 'Tắt';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonDelete => 'Xoá';

  @override
  String get commonEdit => 'Sửa';

  @override
  String get commonShare => 'Chia sẻ';

  @override
  String get commonDone => 'Xong';

  @override
  String get scanTitle => 'Quét QR';

  @override
  String get accountTitle => 'Đồng bộ đám mây';

  @override
  String get accountSignedOutBody =>
      'Dữ liệu luôn nằm trên máy. Đăng nhập Google hoặc Apple để đồng bộ lên đám mây và dùng trên máy khác.';

  @override
  String get accountSignIn => 'Đăng nhập';

  @override
  String get accountSignedIn => 'Đã đăng nhập';

  @override
  String get accountSignOut => 'Đăng xuất';

  @override
  String get accountSignOutTitle => 'Đăng xuất khỏi Penny?';

  @override
  String get accountSignOutBody =>
      'Dữ liệu vẫn nằm trên máy này và trong tài khoản.';

  @override
  String get accountSoon =>
      'Đăng nhập sẽ dùng được khi Penny bật đồng bộ đám mây.';

  @override
  String get syncNow => 'Đồng bộ ngay';

  @override
  String get syncRunning => 'Đang đồng bộ…';

  @override
  String get syncNever => 'Chưa đồng bộ lần nào';

  @override
  String get syncNeedsUnlock => 'Cần xác nhận Face ID để đồng bộ tiếp';

  @override
  String get syncFailed => 'Lần đồng bộ trước chưa xong, Penny sẽ thử lại';

  @override
  String get syncDone => 'Đã đồng bộ';

  @override
  String get syncOffline => 'Cần có mạng để đồng bộ';

  @override
  String get syncSignInAgain =>
      'Khoá trên máy này không còn dùng được. Hãy đăng nhập lại để đồng bộ.';

  @override
  String get syncAuto => 'Tự đồng bộ 6 tiếng một lần';

  @override
  String syncLast(String time) {
    return 'Đồng bộ lần cuối $time';
  }

  @override
  String get scanReceiptNoCamera =>
      'Không mở được camera. Bật quyền camera trong Cài đặt của máy, hoặc chọn Từ ảnh.';

  @override
  String get scanModeQr => 'Mã QR';

  @override
  String get scanModeReceipt => 'Hoá đơn';

  @override
  String get scanReceiptHint => 'Để cả tờ hoá đơn trong khung hình';

  @override
  String get scanReceiptShoot => 'Chụp';

  @override
  String get scanHint => 'Đưa mã QR thanh toán vào khung';

  @override
  String get scanFromPhoto => 'Từ ảnh';

  @override
  String get scanNoCode => 'Không thấy mã QR trong ảnh';

  @override
  String get scanCameraDenied =>
      'Penny cần quyền camera để quét mã. Bật trong Cài đặt của máy.';

  @override
  String get scanCameraFailed =>
      'Không mở được camera. Bạn có thể chọn mã QR từ ảnh.';

  @override
  String get qrOneTime =>
      'Mã này chỉ dùng cho một lần thanh toán nên không lưu làm khoản chi cố định được';

  @override
  String get fixedBillsTitle => 'Thu chi cố định';

  @override
  String get fixedBillsEmpty => 'Lưu tiền nhà, điện, nước để trả nhanh mỗi kỳ';

  @override
  String get fixedBillAdd => 'Thêm khoản chi cố định';

  @override
  String get fixedBillQr => 'MÃ QR';

  @override
  String get fixedBillRescan => 'Quét lại';

  @override
  String get fixedBillNoQr => 'Chưa có mã QR';

  @override
  String get fixedBillScan => 'Quét mã';

  @override
  String get fixedBillName => 'Tên';

  @override
  String get fixedBillNameHint => 'Ví dụ: Tiền nhà';

  @override
  String get fixedBillAmountMode => 'Số tiền';

  @override
  String get amountFixed => 'Cố định';

  @override
  String get amountLast => 'Như lần trước';

  @override
  String get amountAsk => 'Hỏi mỗi lần';

  @override
  String get fixedBillDeadline => 'Hạn trả';

  @override
  String get repeatMonthly => 'Hằng tháng';

  @override
  String get repeatQuarterly => 'Hằng quý';

  @override
  String get repeatOnce => 'Một lần';

  @override
  String get repeatNone => 'Không';

  @override
  String get fixedBillDueDay => 'Ngày';

  @override
  String fixedBillDueDayValue(int day) {
    return 'Ngày $day';
  }

  @override
  String get fixedBillDueDate => 'Ngày đến hạn';

  @override
  String get fixedBillPick => 'Chọn';

  @override
  String get fixedBillRemind => 'Nhắc nhở';

  @override
  String get remind3Days => '3 ngày trước';

  @override
  String get remind1Day => '1 ngày trước';

  @override
  String get remindDueDay => 'Đúng hạn';

  @override
  String get fixedBillNotify => 'Thông báo nhắc trả';

  @override
  String get fixedBillRemindAt => 'Giờ nhắc';

  @override
  String get fixedBillOverdue => 'Nhắc mỗi sáng khi quá hạn';

  @override
  String get fixedBillOverdueBody => 'Tối đa 7 ngày';

  @override
  String get fixedBillDeleteBody => 'Các giao dịch đã ghi vẫn giữ nguyên.';

  @override
  String get fixedBillAccountChangeTitle => 'Đổi tài khoản nhận tiền?';

  @override
  String fixedBillAccountChangeBody(String from, String to) {
    return 'Từ $from sang $to. Các lần trả sau sẽ chuyển vào tài khoản mới.';
  }

  @override
  String get fixedBillAccountChangeConfirm => 'Đổi tài khoản';

  @override
  String get fixedBillPaidThisPeriod => 'Đã trả kỳ này';

  @override
  String fixedBillDueIn(String date) {
    return 'Hạn $date';
  }

  @override
  String get fixedBillSaved => 'Đã lưu khoản cố định';

  @override
  String get confirmTitle => 'Xác nhận thanh toán';

  @override
  String get confirmTo => 'Chuyển đến';

  @override
  String get confirmPayButton => 'Trả ngay';

  @override
  String get confirmPayNoBank => 'Lưu & mở ngân hàng';

  @override
  String get confirmFixedSwitch => 'Chi cố định';

  @override
  String get confirmRemoveFixedTitle => 'Bỏ khoản chi cố định này?';

  @override
  String get confirmAmountCopied =>
      'Đã chép số tiền, dán vào ứng dụng ngân hàng';

  @override
  String get confirmQrInPhotos =>
      'Đã lưu mã QR kèm số tiền vào Ảnh. Trong app ngân hàng chọn Quét QR → Ảnh để tự điền.';

  @override
  String get confirmBankMissing =>
      'Không mở được ứng dụng ngân hàng. Mở thủ công và quét lại mã.';

  @override
  String get pendingHeader => 'Cần xác nhận';

  @override
  String pendingQuestion(String amount, String name) {
    return 'Đã trả $amount cho $name?';
  }

  @override
  String get pendingPaid => 'Đã trả';

  @override
  String get pendingNotThis => 'Không phải';

  @override
  String get pendingConfirmed => 'Đã ghi nhận thanh toán';

  @override
  String get pendingRemoved => 'Đã bỏ giao dịch chờ';

  @override
  String get budgetTitle => 'Ngân sách ngày';

  @override
  String get budgetAmount => 'Mỗi ngày';

  @override
  String get budgetCustomHint => 'Số khác';

  @override
  String get budgetAlerts => 'Cảnh báo';

  @override
  String get budgetNotify => 'Thông báo ngân sách ngày';

  @override
  String get budgetAlert80 => 'Khi dùng 80%';

  @override
  String get budgetAlertOver => 'Khi dùng 100%';

  @override
  String get budgetHideAmounts => 'Ẩn số tiền trên màn hình khoá';

  @override
  String get budgetExcluded => 'Không tính vào ngân sách';

  @override
  String get budgetOff => 'Xoá ngân sách ngày';

  @override
  String get budgetHomeToday => 'Hôm nay';

  @override
  String get homeGoalSetUp => 'Thiết lập mục tiêu';

  @override
  String budgetNoticeUsedHidden(int percent) {
    return 'Đã dùng $percent% ngân sách hôm nay';
  }

  @override
  String get budgetNoticeOverHidden =>
      'Đã chạm ngân sách hôm nay — mở Penny để xem';

  @override
  String budgetNoticeUsed(String spent, String limit) {
    return 'Đã chi $spent trên $limit hôm nay';
  }

  @override
  String budgetNoticeOver(String spent, String over) {
    return 'Đã chi $spent, vượt $over';
  }

  @override
  String budgetNoticeReached(String spent) {
    return 'Đã chi $spent, chạm đủ ngân sách hôm nay';
  }

  @override
  String billNoticeBefore(String name, int days) {
    return '$name đến hạn sau $days ngày';
  }

  @override
  String billNoticeTomorrow(String name) {
    return '$name đến hạn ngày mai';
  }

  @override
  String billNoticeDue(String name) {
    return '$name đến hạn hôm nay';
  }

  @override
  String billNoticeOverdue(String name) {
    return '$name đã quá hạn';
  }

  @override
  String get chartDonut => 'Tròn';

  @override
  String get chartBars => 'Cột';

  @override
  String get chartDaily => 'Ngày';

  @override
  String get chartTrend => '6 tháng';

  @override
  String statsVsLastMonthUp(int percent) {
    return 'Nhiều hơn tháng trước $percent%';
  }

  @override
  String statsVsLastMonthDown(int percent) {
    return 'Ít hơn tháng trước $percent%';
  }

  @override
  String get statsVsLastMonthSame => 'Bằng tháng trước';

  @override
  String statsDailySummary(int day, String amount) {
    return 'Chi theo ngày, cao nhất ngày $day: $amount';
  }

  @override
  String statsTrendSummary(String summary) {
    return 'Chi 6 tháng gần nhất: $summary';
  }

  @override
  String statsAverage(String amount) {
    return 'Trung bình $amount';
  }

  @override
  String get searchTitle => 'Tìm giao dịch';

  @override
  String get searchHint => 'Ghi chú hoặc danh mục';

  @override
  String get searchAllWallets => 'Mọi nguồn tiền';

  @override
  String get searchAllCategories => 'Mọi danh mục';

  @override
  String get searchEmpty => 'Không có giao dịch nào khớp';

  @override
  String get categoriesTitle => 'Danh mục';

  @override
  String get categoriesHint =>
      'Chạm để sửa, ẩn hoặc chuyển giữa Chính và Phụ. Nhấn giữ một danh mục rồi kéo để đổi thứ tự. Thay đổi áp dụng từ tháng này.';

  @override
  String get categoriesRestore => 'Khôi phục';

  @override
  String get categoriesRestoreBody =>
      'Hiện lại mọi danh mục và trả tên, biểu tượng, nhóm mặc định.';

  @override
  String get categoriesHidden => 'Đã ẩn';

  @override
  String get categoriesShow => 'Hiện';

  @override
  String get categoriesHide => 'Ẩn';

  @override
  String get detailTitle => 'Chi tiết';

  @override
  String get detailBill => 'Hoá đơn';

  @override
  String get detailAddPhoto => 'Thêm ảnh';

  @override
  String get detailCamera => 'Chụp ảnh';

  @override
  String get detailLibrary => 'Chọn từ thư viện';

  @override
  String get detailReplace => 'Đổi ảnh';

  @override
  String get detailRemovePhoto => 'Bỏ ảnh';

  @override
  String get detailWallet => 'Nguồn tiền';

  @override
  String get detailCategory => 'Danh mục';

  @override
  String get detailWhen => 'Thời gian';

  @override
  String get detailStatus => 'Trạng thái';

  @override
  String get statusPending => 'Chờ xác nhận';

  @override
  String get statusPaid => 'Đã trả';

  @override
  String get billsTitle => 'Hoá đơn';

  @override
  String get billsEmpty => 'Ảnh hoá đơn bạn thêm vào giao dịch sẽ nằm ở đây';

  @override
  String get photoFailed => 'Chưa lưu được ảnh. Thử lại.';

  @override
  String get exportTitle => 'Xuất dữ liệu';

  @override
  String get exportRange => 'Khoảng thời gian';

  @override
  String get rangeThisMonth => 'Tháng này';

  @override
  String get rangeLastMonth => 'Tháng trước';

  @override
  String get rangeThreeMonths => '3 tháng';

  @override
  String get rangeThisYear => 'Năm nay';

  @override
  String get exportFormat => 'Định dạng';

  @override
  String get exportWarning =>
      'Tệp CSV và PDF không được mã hoá. Ai có tệp đều đọc được. Để chuyển máy, đăng nhập và đồng bộ.';

  @override
  String get exportButton => 'Xuất';

  @override
  String get exportEmpty => 'Không có giao dịch trong khoảng này';

  @override
  String get exportDone => 'Đã tạo tệp';

  @override
  String get exportReportTitle => 'Báo cáo chi tiêu';

  @override
  String get exportColumnDate => 'Ngày';

  @override
  String get exportColumnKind => 'Loại';

  @override
  String get exportColumnCategory => 'Danh mục';

  @override
  String get exportColumnAmount => 'Số tiền';

  @override
  String get exportColumnWallet => 'Nguồn tiền';

  @override
  String get exportColumnNote => 'Ghi chú';

  @override
  String get settingsData => 'Dữ liệu';

  @override
  String get settingsManage => 'Quản lý';

  @override
  String get settingsDemo => 'Dữ liệu mẫu';

  @override
  String get settingsDemoBody =>
      'Xem thử Penny với 3 tháng giao dịch mẫu. Dữ liệu thật vẫn giữ nguyên, tắt để quay lại.';

  @override
  String get homeDemoBanner => 'Đang xem dữ liệu mẫu';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get homeQuickBill => 'Chụp hoá đơn';

  @override
  String get homeQuickManual => 'Thêm';

  @override
  String homePendingCount(int count) {
    return '$count khoản chờ xác nhận';
  }

  @override
  String get homeRecentTitle => 'Gần đây';

  @override
  String get homeSeeAll => 'Tất cả';

  @override
  String get homePickMonth => 'Chọn tháng';

  @override
  String get txBills => 'Hoá đơn';

  @override
  String txMonthBills(String month, int count) {
    return '$month · $count hoá đơn';
  }

  @override
  String get pendingTitle => 'Cần xác nhận';

  @override
  String get pendingShareHint =>
      'Chụp màn hình biên lai trong app ngân hàng, rồi bấm Khớp bằng biên lai';

  @override
  String get budgetDailyMax => 'Số tiền mỗi ngày';

  @override
  String amountShortThousand(int n) {
    return '${n}k';
  }

  @override
  String amountShortMillion(int n) {
    return '$n tr';
  }

  @override
  String get budgetExcludedRow => 'Không tính';

  @override
  String get budgetExcludedNone => 'Không có';

  @override
  String budgetLeftToday(String amount) {
    return 'Còn $amount';
  }

  @override
  String budgetOverToday(String amount) {
    return 'Vượt $amount';
  }

  @override
  String get exportCsvTitle => 'Bảng tính CSV';

  @override
  String get exportCsvBody => 'Mở bằng Excel, Google Sheets, Numbers';

  @override
  String get exportPdfTitle => 'Báo cáo PDF';

  @override
  String get exportPdfBody => 'Tổng chi tiêu và danh sách giao dịch';

  @override
  String get exportWhereHint => 'Chọn nơi lưu: Tệp, Google Drive, AirDrop…';

  @override
  String get confirmSuggested => 'Gợi ý';

  @override
  String get confirmPayFrom => 'Trả từ';

  @override
  String get confirmPickCategory => 'Chọn danh mục';

  @override
  String get fixedBillQrRead => 'Đã đọc mã QR';

  @override
  String get fixedBillPerPeriod => 'Mỗi kỳ';

  @override
  String get fixedBillSaveNew => 'Lưu khoản cố định';

  @override
  String get fixedBillDeleteLink => 'Xoá khoản này';

  @override
  String get detailZoom => 'Phóng to';

  @override
  String get filterTitle => 'Lọc giao dịch';

  @override
  String get filterButton => 'Bộ lọc';

  @override
  String filterButtonActive(int count) {
    return 'Bộ lọc, $count đang bật';
  }

  @override
  String filterButtonCount(int count) {
    return 'Bộ lọc · $count';
  }

  @override
  String get filterSort => 'Sắp xếp';

  @override
  String get sortNewest => 'Mới nhất';

  @override
  String get sortOldest => 'Cũ nhất';

  @override
  String get sortLargest => 'Lớn nhất';

  @override
  String get sortSmallest => 'Nhỏ nhất';

  @override
  String get filterKind => 'Loại';

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterStatus => 'Trạng thái';

  @override
  String get filterPhoto => 'Ảnh hoá đơn';

  @override
  String get filterWithPhoto => 'Có ảnh';

  @override
  String get filterWithoutPhoto => 'Không ảnh';

  @override
  String get filterAmount => 'Số tiền';

  @override
  String get filterMin => 'Từ';

  @override
  String get filterMax => 'Đến';

  @override
  String get filterDays => 'Ngày';

  @override
  String get filterWholeMonth => 'Cả tháng';

  @override
  String get filterCategories => 'Danh mục';

  @override
  String get filterWallets => 'Nguồn tiền';

  @override
  String get filterReset => 'Đặt lại';

  @override
  String get filterShow => 'Xem kết quả';

  @override
  String get filterClear => 'Xoá lọc';

  @override
  String get filterNoMatch => 'Không có giao dịch khớp bộ lọc';

  @override
  String filterAmountFrom(String amount) {
    return 'Từ $amount';
  }

  @override
  String filterAmountTo(String amount) {
    return 'Đến $amount';
  }

  @override
  String filterCountMore(String name, int count) {
    return '$name +$count';
  }

  @override
  String get filterPendingShort => 'Đang chờ';

  @override
  String get detailAmount => 'Số tiền';

  @override
  String get editCategoryTitle => 'Đổi danh mục';

  @override
  String get editWalletTitle => 'Đổi nguồn tiền';

  @override
  String get editSaved => 'Đã lưu thay đổi';

  @override
  String get filterBarTitle => 'Lọc & sắp xếp';

  @override
  String get filterBarNone => 'Chưa lọc';

  @override
  String filterBarActive(int count) {
    return '$count đang bật';
  }

  @override
  String get homeQuickFixedBills => 'Cố Định';

  @override
  String get homePreviousYear => 'Năm trước';

  @override
  String get homeNextYear => 'Năm sau';

  @override
  String get applePayTitle => 'Tự ghi khi trả Apple Pay';

  @override
  String get applePayIntro =>
      'Cài một lần trong app Phím tắt. Sau đó mỗi lần bạn chạm iPhone để trả bằng Apple Pay, Penny tự mở với số tiền và nơi mua đã điền sẵn (vẫn sửa được), bạn chọn danh mục rồi Lưu.';

  @override
  String get applePaySteps => 'Các bước';

  @override
  String get applePayStep1 =>
      'Bấm Tạo ngay bên dưới, rồi chọn Giao dịch (iOS 26: Ví).';

  @override
  String get applePayStep2 =>
      'Chọn thẻ Apple Pay của bạn, chọn Chạy ngay lập tức, rồi bấm Tiếp.';

  @override
  String get applePayStep3 =>
      'Chọn Tự động hóa trống mới (iOS 26: Tạo phím tắt mới), bấm Thêm tác vụ, tìm Penny, chọn Ghi vào Penny.';

  @override
  String get applePayStep4 =>
      'Chạm ô Số tiền, chọn Đầu vào phím tắt, chạm lại rồi chọn số tiền (Amount). Làm tương tự với ô Nơi mua, chọn Điểm bán hàng.';

  @override
  String get applePayStep5 =>
      'Bấm Xong. Lần trả tiền tiếp theo, Penny sẽ tự mở.';

  @override
  String get applePayTry => 'Thử ngay';

  @override
  String get applePayLimits =>
      'Cần iOS 17 trở lên. Chỉ chạy khi chạm thẻ Apple Pay ở quầy thanh toán. iOS không cho app nào tự cài tự động hoá, nên bạn cần tạo một lần theo các bước.';

  @override
  String get categoryMore => 'Xem tất cả';

  @override
  String get categoryAllTitle => 'Tất cả danh mục';

  @override
  String get rangeTitle => 'Chọn ngày';

  @override
  String get rangePickStart =>
      'Chạm một ngày, hoặc thêm ngày cuối để chọn khoảng';

  @override
  String get rangePickEnd => 'chạm thêm ngày cuối nếu cần khoảng';

  @override
  String get rangeLast7 => '7 ngày qua';

  @override
  String get rangeLast30 => '30 ngày qua';

  @override
  String get rangePreviousMonth => 'Tháng trước';

  @override
  String get rangeNextMonth => 'Tháng sau';

  @override
  String get rangeApply => 'Áp dụng';

  @override
  String get rangeStartMissing => 'Chọn ít nhất một ngày';

  @override
  String get rangeModeDays => 'Ngày';

  @override
  String get rangeModeMonth => 'Tháng';

  @override
  String get rangeModeYear => 'Năm';

  @override
  String rangeYear(String year) {
    return 'Năm $year';
  }

  @override
  String statsVsLastYearUp(int percent) {
    return 'Nhiều hơn năm trước $percent%';
  }

  @override
  String statsVsLastYearDown(int percent) {
    return 'Ít hơn năm trước $percent%';
  }

  @override
  String get statsVsLastYearSame => 'Bằng năm trước';

  @override
  String statsVsBeforeUp(int percent) {
    return 'Nhiều hơn kỳ trước $percent%';
  }

  @override
  String statsVsBeforeDown(int percent) {
    return 'Ít hơn kỳ trước $percent%';
  }

  @override
  String get statsVsBeforeSame => 'Bằng kỳ trước';

  @override
  String homeRemainingIn(String month) {
    return 'Còn lại $month';
  }

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingNext => 'Tiếp';

  @override
  String get onboardingStart => 'Bắt đầu';

  @override
  String get onboardingRecordTitle => 'Ghi chi tiêu trong vài giây';

  @override
  String get onboardingRecordBody =>
      'Nhập tay, hoặc để Apple Pay gửi số tiền sang Penny.';

  @override
  String get onboardingQrTitle => 'Quét QR, trả tiền nhanh';

  @override
  String get onboardingQrBody =>
      'Quét mã QR thanh toán: Penny ghi sẵn khoản chi rồi mở app ngân hàng cho bạn.';

  @override
  String get onboardingInsightTitle => 'Biết tiền đi đâu';

  @override
  String get onboardingInsightBody =>
      'Ngân sách ngày, thu chi cố định có nhắc hạn, và biểu đồ theo ngày, tháng, năm.';

  @override
  String onboardingPage(int page, int total) {
    return 'Trang $page trên $total';
  }

  @override
  String get settingsCrashReports => 'Gửi báo lỗi';

  @override
  String get settingsCrashReportsInfo =>
      'Bật (mặc định): khi Penny gặp lỗi, máy gửi báo lỗi về Firebase Crashlytics của Google để tìm nguyên nhân. Báo lỗi gồm lỗi gì, ở bước nào, các bước ngay trước đó, đời máy và phiên bản ứng dụng.\n\nPenny không gửi số tiền, ghi chú, người nhận hay ảnh hoá đơn.\n\nTắt: không gửi gì, và xoá các báo lỗi còn chờ trên máy.';

  @override
  String get screenErrorTitle => 'Chưa mở được phần này';

  @override
  String get screenErrorBody => 'Penny gặp lỗi khi hiện màn hình. Hãy thử lại.';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get settingsOsBackup => 'Đưa vào bản sao lưu iPhone';

  @override
  String get settingsOsBackupInfo =>
      'Bật: mỗi khi iPhone tự sao lưu (iCloud Backup trong Cài đặt iOS, hoặc sao lưu qua máy tính), dữ liệu Penny được chép kèm. Penny không tự tải gì lên.\n\nLấy lại: chỉ khi khôi phục cả iPhone, ví dụ lúc cài máy mới từ bản sao lưu đó.\n\nKhác đồng bộ: đồng bộ cần đăng nhập, chạy mỗi 6 giờ và dùng được trên nhiều máy.\n\nTắt (mặc định): dữ liệu chỉ nằm trên máy này, và trên đám mây nếu bạn đồng bộ.';

  @override
  String get billActionPayNow => 'Trả ngay';

  @override
  String get billActionPaid => 'Đã trả';

  @override
  String get fixedBillSaveQr => 'Lưu ảnh QR';

  @override
  String get fixedBillQrSaved => 'Đã lưu ảnh QR vào Ảnh';

  @override
  String get photosDenied =>
      'Penny chưa được phép lưu vào Ảnh. Bật trong Cài đặt iPhone.';

  @override
  String get settingsBillAlbum => 'Lưu hoá đơn vào album Penny';

  @override
  String get settingsBillAlbumInfo =>
      'Bật: mỗi ảnh hoá đơn bạn chụp hoặc chọn được chép thêm vào album \"Penny\" trong ứng dụng Ảnh. Cần quyền truy cập Ảnh.\n\nẢnh trong album thuộc thư viện Ảnh: nếu bật iCloud Ảnh, iOS có thể tải chúng lên iCloud, và xoá giao dịch không xoá ảnh trong album.\n\nTắt (mặc định): ảnh hoá đơn chỉ nằm trong Penny, và trên đám mây nếu bạn đồng bộ.';

  @override
  String get receiptFromPhoto => 'Khớp bằng biên lai';

  @override
  String get receiptNoAmount => 'Không đọc được số tiền trên ảnh này';

  @override
  String get receiptUsed => 'Biên lai này đã dùng để xác nhận rồi';

  @override
  String receiptMatched(String amount) {
    return 'Đã xác nhận $amount bằng biên lai';
  }

  @override
  String receiptNoMatch(String amount) {
    return 'Không có khoản chờ nào $amount quanh giờ trên biên lai';
  }

  @override
  String get receiptPickTitle => 'Biên lai này cho khoản nào?';

  @override
  String get paymentMethodsTitle => 'Hình thức thanh toán';

  @override
  String get paymentMethodsIntro =>
      'Mỗi cách trả tiền có một cách ghi vào Penny nhanh nhất.';

  @override
  String get paymentCashTitle => 'Tiền mặt';

  @override
  String get paymentCashBody =>
      'Bấm Nhập tay, gõ số tiền, chọn danh mục rồi Lưu.';

  @override
  String get paymentQrTitle => 'QR thanh toán, chuyển khoản';

  @override
  String get paymentQrBody =>
      'Quét mã QR trong Penny: Penny ghi sẵn khoản chi rồi mở app ngân hàng. Trả xong, bấm Đã trả, hoặc chia sẻ ảnh biên lai từ app ngân hàng sang Penny để tự xác nhận.';

  @override
  String get paymentCardTitle => 'Thẻ, hoá đơn giấy';

  @override
  String get paymentCardBody =>
      'Chụp hoá đơn: chụp xong chọn danh mục, ảnh được lưu kèm giao dịch.';

  @override
  String get paymentApplePayTitle => 'Apple Pay';

  @override
  String get paymentApplePayBody =>
      'Cài một lần trong app Phím tắt: mỗi lần chạm iPhone trả tiền, Penny tự mở với số tiền và nơi mua điền sẵn.';

  @override
  String get paymentApplePayReady =>
      'Penny tự mở sau mỗi lần bạn chạm iPhone trả tiền ở quầy.';

  @override
  String get paymentNeedsSetup => 'Cần cài đặt';

  @override
  String get paymentReady => 'Sẵn sàng';

  @override
  String get paymentSetUp => 'Cài đặt';

  @override
  String get confirmPayeeBank => 'Ngân hàng';

  @override
  String get confirmPayeeAccount => 'Số tài khoản';

  @override
  String get confirmPayeeHolder => 'Chủ tài khoản';

  @override
  String get confirmPayeeNotInCode => 'Không có trong mã';

  @override
  String get confirmPayeeUnknown => 'Không rõ người nhận';

  @override
  String confirmUnknownBank(String bin) {
    return 'Mã ngân hàng $bin';
  }

  @override
  String get settingsMockScan => 'Quét QR giả lập';

  @override
  String get settingsMockScanBody =>
      'Mỗi lần quét đều thành công ngay với một mã mẫu, để vào màn xác nhận thanh toán. Chỉ có ở bản debug.';

  @override
  String get permissionNotifications => 'Thông báo';

  @override
  String get permissionCamera => 'Camera';

  @override
  String get permissionPhotos => 'Ảnh';

  @override
  String permissionTitle(String name) {
    return 'Bật quyền $name cho Penny';
  }

  @override
  String get permissionNotificationsWhy =>
      'Penny cần quyền thông báo để nhắc hạn các khoản thu chi cố định và báo khi chạm ngân sách ngày. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get permissionCameraWhy =>
      'Penny cần camera để quét mã QR thanh toán. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get permissionPhotosWhy =>
      'Penny cần quyền Ảnh để lưu ảnh mã QR. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get permissionStepOpen => 'Chạm \"Mở Cài đặt\" bên dưới';

  @override
  String permissionStepPick(String name) {
    return 'Chọn mục $name';
  }

  @override
  String get permissionStepTurnOn => 'Bật quyền, rồi quay lại Penny';

  @override
  String get permissionOpenSettings => 'Mở Cài đặt';

  @override
  String get permissionLater => 'Để sau';

  @override
  String get widgetLeftTitle => 'Còn lại tháng này';

  @override
  String get widgetScan => 'Quét QR';

  @override
  String widgetDaysLeft(int count) {
    return 'Còn $count ngày';
  }

  @override
  String widgetPerDay(String amount) {
    return '$amount/ngày';
  }

  @override
  String get widgetWeekTitle => '7 ngày qua';

  @override
  String get widgetDueTitle => 'Sắp đến hạn';

  @override
  String get widgetNothingDue => 'Không có khoản nào sắp đến hạn';

  @override
  String get fixedBillNeedName => 'Cần đặt tên';

  @override
  String get fixedBillQrOptional => 'Không bắt buộc. Có mã thì trả nhanh hơn.';

  @override
  String get fixedBillRemoveQr => 'Bỏ mã QR';

  @override
  String get catColorCustom => 'Màu tuỳ chọn';

  @override
  String get catColorHex => 'Mã màu ARGB';

  @override
  String get catColorHexInvalid => 'Mã màu gồm 8 ký tự ARGB hoặc 6 ký tự RGB';

  @override
  String get catColorAlpha => 'A · Độ đậm';

  @override
  String get catColorRed => 'R · Đỏ';

  @override
  String get catColorGreen => 'G · Xanh lá';

  @override
  String get catColorBlue => 'B · Xanh dương';

  @override
  String get catToneRandom => 'Ngẫu nhiên';

  @override
  String get savingsTargetLabel => 'Mục tiêu mỗi tháng';

  @override
  String get savingsAmountLabel => 'Số tiền';

  @override
  String get savingsAdd => 'Ghi vào';

  @override
  String get savingsAdded => 'Đã ghi khoản để dành';

  @override
  String get savingsRemind => 'Nhắc tiết kiệm';

  @override
  String get savingsRemindAt => 'Giờ nhắc';

  @override
  String get savingsNoTarget => 'Nhập mục tiêu mỗi tháng để theo dõi';

  @override
  String get savingsReached => 'Đã đạt mục tiêu tháng này';

  @override
  String get savingsHome => 'Tiết kiệm';

  @override
  String get savingsNotice =>
      'Đầu tháng rồi, nhớ để dành cho mục tiêu tiết kiệm và đầu tư nhé';

  @override
  String savingsRemindBody(int days) {
    return '$days ngày đầu tháng, cho tới khi đạt các mục tiêu';
  }

  @override
  String savingsLeft(String amount) {
    return 'Còn $amount nữa là đạt mục tiêu';
  }

  @override
  String savingsOver(String amount) {
    return 'Vượt mục tiêu $amount';
  }

  @override
  String get savingsRemindTitle => 'Nhắc nhở';

  @override
  String get savingsNone => 'Chưa có khoản tiết kiệm nào tháng này';

  @override
  String savingsGoalCard(int month) {
    return 'Tiết kiệm tháng $month';
  }

  @override
  String investGoalCard(int month) {
    return 'Đầu tư tháng $month';
  }

  @override
  String get investNone => 'Chưa có khoản đầu tư nào tháng này';

  @override
  String get investHome => 'Đầu tư';

  @override
  String get investAdd => 'Ghi vào';

  @override
  String get savingsSourceLabel => 'Nguồn tiền';

  @override
  String get walletsTitle => 'Nguồn tiền';

  @override
  String get walletsIntro =>
      'Thêm thẻ tín dụng để theo dõi dư nợ: chi bằng thẻ làm tăng nợ, giao dịch Trả nợ thẻ làm giảm nợ.';

  @override
  String get walletAdd => 'Thêm nguồn';

  @override
  String get walletAddCard => 'Thêm thẻ';

  @override
  String get walletAddTitle => 'Nguồn tiền mới';

  @override
  String get walletName => 'Tên';

  @override
  String get walletNameHint => 'Ví dụ: Ví Zalo';

  @override
  String get walletNameHintCredit => 'Ví dụ: Visa Techcombank';

  @override
  String get walletNeedName => 'Đặt tên cho nguồn tiền';

  @override
  String get walletKindStandard => 'Tiền / tài khoản';

  @override
  String get walletKindCredit => 'Thẻ tín dụng';

  @override
  String get walletOwed => 'Dư nợ';

  @override
  String get walletOwedNow => 'Dư nợ hiện tại';

  @override
  String get walletOwedHint => 'Theo sao kê hoặc app ngân hàng';

  @override
  String get walletOwedExplain =>
      'Dư nợ = số đã cập nhật + chi bằng thẻ − các lần trả thẻ. Sửa con số ở trên để cập nhật số dư theo sao kê.';

  @override
  String get walletUpdateOwed => 'Cập nhật';

  @override
  String get walletOwedSaved => 'Đã cập nhật dư nợ';

  @override
  String get walletSaved => 'Đã thêm nguồn tiền';

  @override
  String get walletInUse =>
      'Nguồn này đã có giao dịch hoặc khoản thu chi cố định nên không xoá được';

  @override
  String get confirmMarkPaid => 'Đã trả';

  @override
  String get confirmMarkedPaid => 'Đã ghi là đã trả';

  @override
  String get confirmBillAmountHint => 'Số tiền kỳ này, sửa nếu tháng này khác';

  @override
  String get savingsAddCard => 'Ghi khoản tiết kiệm';

  @override
  String get investAddCard => 'Ghi khoản đầu tư';

  @override
  String get categoriesRename => 'Đổi tên';

  @override
  String get categoriesLook => 'Biểu tượng và màu';

  @override
  String get categoriesMoveEarlier => 'Chuyển lên trước';

  @override
  String get categoriesMoveLater => 'Chuyển ra sau';

  @override
  String budgetHomeValue(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String get budgetHomeSet => 'Đặt ngân sách ngày';

  @override
  String budgetHomeLeft(String amount) {
    return 'Ngân sách ngày · còn $amount';
  }

  @override
  String budgetHomeOver(String amount) {
    return 'Ngân sách ngày · vượt $amount';
  }

  @override
  String get categoriesHiddenHeader => 'ĐÃ ẨN';

  @override
  String get walletsReorderHint =>
      'Nhấn giữ một nguồn rồi kéo để đổi thứ tự xuất hiện.';

  @override
  String get walletsCreditHeader => 'Tín dụng';

  @override
  String get fixedIncomeEmpty => 'Lưu lương, tiền cho thuê để ghi nhanh mỗi kỳ';

  @override
  String get fixedIncomeAdd => 'Thêm khoản thu cố định';

  @override
  String get fixedIncomeDeadline => 'Hạn thu';

  @override
  String get fixedIncomeNotify => 'Thông báo nhắc thu';

  @override
  String get fixedIncomeReceivedThisPeriod => 'Đã thu kỳ này';

  @override
  String get fixedReceiveInto => 'Nhận vào';

  @override
  String get fixedMarkSpent => 'Đã chi';

  @override
  String get fixedMarkReceived => 'Đã thu';

  @override
  String get fixedMarkedSpent => 'Đã ghi khoản chi';

  @override
  String get fixedMarkedReceived => 'Đã ghi khoản thu';

  @override
  String get fixedRepeat => 'Lặp lại';

  @override
  String get fixedDue => 'Hạn';

  @override
  String fixedDueMonthly(int day) {
    return 'Ngày $day mỗi tháng';
  }

  @override
  String get fixedRemind => 'Nhắc nhở';

  @override
  String get fixedRemindOff => 'Tắt';

  @override
  String fixedOverdue(String date) {
    return 'Quá hạn $date';
  }

  @override
  String get fixedAmountAsk => 'Nhập số tiền kỳ này';

  @override
  String get scanFixedExpenses => 'Chi cố định';

  @override
  String get fixedAmountRow => 'Số tiền mỗi kỳ';

  @override
  String get fixedRemindWhen => 'Nhắc lúc';

  @override
  String get transactionTitleHint => 'Tiêu đề';

  @override
  String get transactionDescHint => 'Mô tả (không bắt buộc)';

  @override
  String get notifTitle => 'Thông báo';

  @override
  String get notifEmpty => 'Chưa có thông báo nào';

  @override
  String get notifMarkAll => 'Đọc hết';

  @override
  String notifUnreadCount(int count) {
    return '$count chưa đọc';
  }

  @override
  String get notifUnread => 'Chưa đọc';

  @override
  String notifSpent(String name) {
    return 'Đã chi: $name';
  }

  @override
  String notifReceived(String name) {
    return 'Đã nhận: $name';
  }

  @override
  String notifPendingNew(String name) {
    return 'Chờ bạn xác nhận: $name';
  }

  @override
  String notifPendingDone(String name) {
    return 'Đã xác nhận trả: $name';
  }

  @override
  String get fixedDescription => 'Mô tả';

  @override
  String get fixedDescriptionHint => 'Mô tả (không bắt buộc)';

  @override
  String get transactionTextHeader => 'Tiêu đề và mô tả';

  @override
  String get transactionInfoHeader => 'Thông tin';

  @override
  String get walletCardHeader => 'Ví';

  @override
  String get savingsAddAction => 'Thêm tiết kiệm';

  @override
  String get investAddAction => 'Thêm đầu tư';

  @override
  String get fixedBillUnpaid => 'Chưa trả';

  @override
  String get fixedIncomeUnreceived => 'Chưa thu';

  @override
  String get fixedOverdueStatus => 'Quá hạn';

  @override
  String get detailTime => 'Giờ';

  @override
  String get walletsTabAccounts => 'Tài khoản';

  @override
  String get walletsTabCredit => 'Tín dụng';

  @override
  String get walletsHiddenHeader => 'Đang ẩn';

  @override
  String get walletsHiddenHint =>
      'Nguồn đang ẩn không hiện khi chọn nguồn, bấm biểu tượng mắt để hiện lại.';

  @override
  String get walletsNoneShown => 'Chưa có nguồn nào đang hiện.';

  @override
  String get walletsNoCardShown => 'Chưa có thẻ nào đang hiện.';

  @override
  String get walletShow => 'Hiện nguồn này';

  @override
  String get walletShownInPickers => 'Hiện';

  @override
  String get walletHiddenInPickers => 'Ẩn';

  @override
  String get walletDefault => 'Mặc định';

  @override
  String get walletsDefaultHint =>
      'Bật Mặc định trong trang của một nguồn để nguồn đó được chọn sẵn khi ghi giao dịch.';

  @override
  String get walletsAccountsHeader => 'Tiền mặt, ví & ngân hàng';

  @override
  String get cardDetails => 'Thông tin';

  @override
  String get statsChartTitle => 'Biểu đồ';

  @override
  String get seedCategoryRestaurant => 'Nhà hàng';

  @override
  String get seedCategoryGrocery => 'Đi chợ';

  @override
  String get seedCategoryDelivery => 'Đặt đồ ăn';

  @override
  String get seedCategorySnack => 'Ăn vặt';

  @override
  String get seedCategoryTea => 'Trà sữa';

  @override
  String get seedCategoryBeer => 'Bia rượu';

  @override
  String get seedCategoryFuel => 'Xăng xe';

  @override
  String get seedCategoryParking => 'Gửi xe';

  @override
  String get seedCategoryTaxi => 'Taxi';

  @override
  String get seedCategoryBus => 'Xe buýt';

  @override
  String get seedCategoryCarCare => 'Bảo dưỡng xe';

  @override
  String get seedCategoryToll => 'Phí cầu đường';

  @override
  String get seedCategoryClothes => 'Quần áo';

  @override
  String get seedCategoryCosmetics => 'Mỹ phẩm';

  @override
  String get seedCategoryHaircut => 'Cắt tóc';

  @override
  String get seedCategoryElectronics => 'Đồ điện tử';

  @override
  String get seedCategoryFurniture => 'Nội thất';

  @override
  String get seedCategoryHousehold => 'Đồ gia dụng';

  @override
  String get seedCategoryRent => 'Tiền thuê nhà';

  @override
  String get seedCategoryElectric => 'Điện';

  @override
  String get seedCategoryWater => 'Nước';

  @override
  String get seedCategoryGas => 'Gas';

  @override
  String get seedCategoryInternet => 'Internet';

  @override
  String get seedCategoryPhone => 'Điện thoại';

  @override
  String get seedCategoryRepair => 'Sửa chữa';

  @override
  String get seedCategoryLaundry => 'Giặt ủi';

  @override
  String get seedCategoryMedicine => 'Thuốc men';

  @override
  String get seedCategoryHospital => 'Khám bệnh';

  @override
  String get seedCategoryDentist => 'Nha khoa';

  @override
  String get seedCategoryInsurance => 'Bảo hiểm';

  @override
  String get seedCategoryMovie => 'Phim ảnh';

  @override
  String get seedCategoryMusic => 'Âm nhạc';

  @override
  String get seedCategoryGame => 'Game';

  @override
  String get seedCategoryBook => 'Sách';

  @override
  String get seedCategoryKaraoke => 'Karaoke';

  @override
  String get seedCategoryParty => 'Tiệc tùng';

  @override
  String get seedCategoryHotel => 'Khách sạn';

  @override
  String get seedCategorySubscription => 'Đăng ký dịch vụ';

  @override
  String get seedCategoryFlower => 'Hoa';

  @override
  String get seedCategoryBaby => 'Em bé';

  @override
  String get seedCategoryParents => 'Biếu bố mẹ';

  @override
  String get seedCategoryCharity => 'Từ thiện';

  @override
  String get seedCategoryTemple => 'Lễ chùa';

  @override
  String get seedCategoryCourse => 'Khoá học';

  @override
  String get seedCategoryStationery => 'Văn phòng phẩm';

  @override
  String get seedCategoryTax => 'Thuế';

  @override
  String get seedCategoryLoan => 'Trả nợ';

  @override
  String get seedCategoryFee => 'Phí ngân hàng';

  @override
  String get seedCategoryFine => 'Tiền phạt';

  @override
  String get seedIncomeInterest => 'Lãi tiết kiệm';

  @override
  String get seedIncomeDividend => 'Cổ tức';

  @override
  String get seedIncomeInvest => 'Lãi đầu tư';

  @override
  String get seedIncomeBusiness => 'Kinh doanh';

  @override
  String get seedIncomeRent => 'Cho thuê';

  @override
  String get seedIncomeSideJob => 'Công việc phụ';

  @override
  String get seedIncomeOvertime => 'Làm thêm giờ';

  @override
  String get seedIncomeCommission => 'Hoa hồng';

  @override
  String get seedIncomeTip => 'Tiền tip';

  @override
  String get seedIncomeTeaching => 'Dạy thêm';

  @override
  String get seedIncomeContent => 'Làm nội dung';

  @override
  String get seedIncomeRoyalty => 'Bản quyền';

  @override
  String get seedIncomeAllowance => 'Trợ cấp';

  @override
  String get seedIncomePension => 'Lương hưu';

  @override
  String get seedIncomeScholarship => 'Học bổng';

  @override
  String get seedIncomeFamily => 'Gia đình cho';

  @override
  String get seedIncomeGift => 'Được tặng';

  @override
  String get seedIncomePrize => 'Trúng thưởng';

  @override
  String get seedIncomeRefund => 'Hoàn tiền';

  @override
  String get seedIncomeCashback => 'Hoàn tiền thẻ';

  @override
  String get seedIncomeDebtBack => 'Thu nợ';

  @override
  String get seedIncomeCrypto => 'Tiền số';

  @override
  String get catSuggestions => 'Gợi ý';

  @override
  String get catSuggestBreakfast => 'Ăn sáng';

  @override
  String get catSuggestLunch => 'Ăn trưa';

  @override
  String get catSuggestDinner => 'Ăn tối';

  @override
  String get catSuggestFruit => 'Trái cây';

  @override
  String get catSuggestVegetable => 'Rau củ';

  @override
  String get catSuggestCake => 'Bánh kẹo';

  @override
  String get catSuggestIceCream => 'Kem';

  @override
  String get catSuggestSmoking => 'Thuốc lá';

  @override
  String get catSuggestFlight => 'Vé máy bay';

  @override
  String get catSuggestTrain => 'Vé tàu';

  @override
  String get catSuggestCarRental => 'Thuê xe';

  @override
  String get catSuggestCarWash => 'Rửa xe';

  @override
  String get catSuggestBicycle => 'Xe máy';

  @override
  String get catSuggestShoes => 'Giày dép';

  @override
  String get catSuggestBag => 'Túi xách';

  @override
  String get catSuggestJewelry => 'Trang sức';

  @override
  String get catSuggestWatch => 'Đồng hồ';

  @override
  String get catSuggestToy => 'Đồ chơi';

  @override
  String get catSuggestTuition => 'Học phí';

  @override
  String get catSuggestLanguage => 'Ngoại ngữ';

  @override
  String get catSuggestGym => 'Phòng gym';

  @override
  String get catSuggestSwim => 'Bơi lội';

  @override
  String get catSuggestYoga => 'Yoga';

  @override
  String get catSuggestFootball => 'Đá bóng';

  @override
  String get catSuggestMassage => 'Massage';

  @override
  String get catSuggestNails => 'Làm móng';

  @override
  String get catSuggestVitamin => 'Thực phẩm chức năng';

  @override
  String get catSuggestVet => 'Thú y';

  @override
  String get catSuggestPetFood => 'Thức ăn thú cưng';

  @override
  String get catSuggestHousekeeper => 'Giúp việc';

  @override
  String get catSuggestBuilding => 'Phí chung cư';

  @override
  String get catSuggestTelevision => 'Truyền hình';

  @override
  String get catSuggestGarden => 'Cây cảnh';

  @override
  String get catSuggestCamera => 'Máy ảnh';

  @override
  String get catSuggestHeadphones => 'Phụ kiện công nghệ';

  @override
  String get catSuggestCloud => 'Lưu trữ đám mây';

  @override
  String get catSuggestSoftware => 'Phần mềm';

  @override
  String get catSuggestConcert => 'Xem ca nhạc';

  @override
  String get catSuggestTheater => 'Xem kịch';

  @override
  String get catSuggestBirthday => 'Sinh nhật';

  @override
  String get catSuggestWedding => 'Đám cưới';

  @override
  String get catSuggestLuckyMoney => 'Lì xì';

  @override
  String get catSuggestSouvenir => 'Quà lưu niệm';

  @override
  String get catSuggestShipping => 'Phí giao hàng';

  @override
  String get catSuggestPrinting => 'In ấn';

  @override
  String get catSuggestIncomeOnlineShop => 'Bán hàng online';

  @override
  String get catSuggestIncomeTetBonus => 'Thưởng Tết';

  @override
  String get catSuggestIncomeProjectBonus => 'Thưởng dự án';

  @override
  String get catSuggestIncomeLuckyMoneyIn => 'Tiền lì xì';

  @override
  String get catSuggestIncomeMealAllowance => 'Phụ cấp ăn trưa';

  @override
  String get catSuggestIncomeTravelAllowance => 'Phụ cấp đi lại';

  @override
  String get catSuggestIncomeConsulting => 'Tư vấn';

  @override
  String get catSuggestIncomeDesign => 'Thiết kế';

  @override
  String get catSuggestIncomeCoding => 'Lập trình';

  @override
  String get catSuggestIncomeWriting => 'Viết lách';

  @override
  String get catSuggestIncomeTranslation => 'Dịch thuật';

  @override
  String get catSuggestIncomePhotography => 'Chụp ảnh';

  @override
  String get catSuggestIncomeDriving => 'Chạy xe';

  @override
  String get catSuggestIncomeCourier => 'Giao hàng';

  @override
  String get catSuggestIncomeRoomRent => 'Cho thuê phòng';

  @override
  String get catSuggestIncomeSecondHand => 'Bán đồ cũ';

  @override
  String get catSuggestIncomeTaxRefund => 'Hoàn thuế';

  @override
  String get catSuggestIncomeClaim => 'Bảo hiểm chi trả';

  @override
  String get catSuggestIncomeCompensation => 'Bồi thường';

  @override
  String get catSuggestIncomeAffiliate => 'Tiếp thị liên kết';

  @override
  String get catSuggestIncomeAds => 'Quảng cáo';

  @override
  String get catSuggestIncomeGoldSale => 'Bán vàng';

  @override
  String get seedCategoryFood => 'Ăn uống';

  @override
  String get seedCategoryTransport => 'Di chuyển';

  @override
  String get seedCategoryShopping => 'Mua sắm';

  @override
  String get seedCategoryHousing => 'Nhà cửa';

  @override
  String get seedCategoryBills => 'Hoá đơn';

  @override
  String get seedCategoryTravel => 'Du lịch';

  @override
  String get seedCategoryEntertainment => 'Giải trí';

  @override
  String get seedCategoryDating => 'Hẹn hò';

  @override
  String get seedCategoryEducation => 'Học tập';

  @override
  String get seedCategoryGifts => 'Hiếu hỉ';

  @override
  String get seedCategoryHealth => 'Sức khoẻ';

  @override
  String get seedCategorySport => 'Thể thao';

  @override
  String get seedCategorySavings => 'Tiết kiệm';

  @override
  String get seedCategoryInvest => 'Đầu tư';

  @override
  String get seedCategoryOther => 'Chưa rõ';

  @override
  String get seedCategoryOtherOld => 'Khác';

  @override
  String get seedCategorySalary => 'Lương';

  @override
  String get seedCategoryBonus => 'Thưởng';

  @override
  String get seedCategorySelling => 'Bán đồ';

  @override
  String get seedCategoryFreelance => 'Freelancer';

  @override
  String get seedCategoryOtherIncome => 'Chưa rõ';

  @override
  String get seedBillSalary => 'Tiền lương';

  @override
  String get seedBillRent => 'Tiền nhà trọ';

  @override
  String get seedBillRentUtilities => 'Tiền điện nước nhà trọ';

  @override
  String get seedWalletCash => 'Tiền mặt';

  @override
  String get seedWalletMomoLater => 'MoMo Ví Trả Sau';

  @override
  String get demoPho => 'Phở bò';

  @override
  String get demoLunch => 'Cơm trưa';

  @override
  String get demoCoffee => 'Cà phê';

  @override
  String get demoFuel => 'Đổ xăng';

  @override
  String get demoSupermarket => 'Siêu thị';

  @override
  String get demoMovie => 'Xem phim';

  @override
  String get demoPharmacy => 'Nhà thuốc';

  @override
  String get demoRent => 'Tiền nhà';

  @override
  String get demoPower => 'Tiền điện';

  @override
  String get applePaySampleMerchant => 'Siêu thị';

  @override
  String get fixedTotalsTitle => 'Tổng mỗi kỳ';

  @override
  String get fixedTotalIncome => 'Thu cố định';

  @override
  String get fixedTotalExpense => 'Chi cố định';

  @override
  String get fixedTotalAvailable => 'Khả dụng';

  @override
  String get fixedTotalsNote => 'Không tính khoản hỏi mỗi lần';

  @override
  String get detailPlatform => 'Nền tảng';

  @override
  String get platformNone => 'Không có';

  @override
  String get seedCategoryAi => 'AI';

  @override
  String get seedCategoryCoffee => 'Cà phê';

  @override
  String get seedCategoryBeauty => 'Làm đẹp';

  @override
  String get seedCategoryPets => 'Thú cưng';

  @override
  String get seedCategoryKids => 'Con cái';

  @override
  String get applePaySetup => 'Tạo ngay';

  @override
  String get fixedUndoPaid => 'Hoàn tác';

  @override
  String get fixedUndonePaid => 'Đã hoàn tác, kỳ này chưa chi';

  @override
  String get fixedUndoneReceived => 'Đã hoàn tác, kỳ này chưa thu';

  @override
  String get fixedExpenseListTitle => 'Khoản chi cố định';

  @override
  String get fixedIncomeListTitle => 'Khoản thu cố định';

  @override
  String get fixedReorderHint =>
      'Nhấn giữ một khoản rồi kéo để đổi thứ tự. Khoản mới thêm nằm cuối danh sách.';

  @override
  String get budgetAlert50 => 'Khi dùng 50%';

  @override
  String get logRemindTitle => 'Nhắc ghi chi tiêu';

  @override
  String get logRemindInfo =>
      'Penny nhắc bạn ghi chi tiêu mỗi ngày vào các giờ bạn chọn, kể cả khi bạn không mở ứng dụng.\n\nChạm vào thông báo để mở ngay màn thêm giao dịch.\n\nCác lời nhắc này không nằm trong màn Thông báo.';

  @override
  String get logRemindOn => 'Nhắc mỗi ngày';

  @override
  String get logRemindTimes => 'Giờ nhắc';

  @override
  String get logRemindMorning => 'Buổi sáng';

  @override
  String get logRemindNoon => 'Buổi trưa';

  @override
  String get logRemindEvening => 'Chiều tối';

  @override
  String get logNoticeMorning =>
      'Sáng nay bạn đã mua gì chưa? Ghi lại chỉ mất vài giây.';

  @override
  String get logNoticeNoon => 'Ăn trưa xong rồi? Ghi luôn khoản vừa chi nhé.';

  @override
  String get logNoticeEvening =>
      'Đi chợ, mua sắm xong rồi? Ghi lại các khoản chi hôm nay nhé.';

  @override
  String get categoriesMain => 'Chính';

  @override
  String get categoriesSecondary => 'Phụ';

  @override
  String get categoriesToMain => 'Chuyển sang Chính';

  @override
  String get categoriesToSecondary => 'Chuyển sang Phụ';

  @override
  String get bankHandoffTitle => 'Mã QR đã lưu vào Ảnh';

  @override
  String bankHandoffStep1(String bank) {
    return 'Bấm Mở $bank bên dưới.';
  }

  @override
  String bankHandoffStep2(String bank) {
    return 'Trong $bank, chọn Quét QR rồi chọn ảnh từ thư viện.';
  }

  @override
  String get bankHandoffStep3 =>
      'Chọn ảnh mới nhất. Người nhận, số tiền và nội dung sẽ tự điền.';

  @override
  String get bankHandoffStep3Paste =>
      'Chọn ảnh mới nhất, rồi dán số tiền đã chép.';

  @override
  String bankHandoffOpen(String bank) {
    return 'Mở $bank';
  }

  @override
  String get applePayNewStep1 =>
      'Bấm Tạo ngay bên dưới. Nếu thấy nút Sửa ở góc trên, bấm vào đó.';

  @override
  String get applePayNewStep2 => 'Chọn Tự động hóa, kéo xuống rồi chọn Ví.';

  @override
  String get applePayNewStep3 =>
      'Ở ô tìm kiếm bên dưới, tìm Penny rồi chọn Ghi vào Penny.';

  @override
  String get applePayNewStep4 =>
      'Chạm ô Số tiền, bấm Chọn biến, chọn Giao dịch, chạm lại Giao dịch rồi chọn số tiền (Amount). Làm tương tự với ô Nơi mua, chọn Điểm bán hàng.';

  @override
  String get applePayNewStep5 =>
      'Bấm nút quay lại để lưu. Lần trả tiền tiếp theo, Penny sẽ tự mở.';

  @override
  String get detailPlace => 'Vị trí';

  @override
  String get placeNone => 'Không có';

  @override
  String get placeHint => 'Tên quán, địa chỉ';

  @override
  String get placeUseCurrent => 'Dùng vị trí hiện tại';

  @override
  String get placeLocating => 'Đang lấy vị trí';

  @override
  String get placeOpenMap => 'Mở bản đồ';

  @override
  String get placeFailed =>
      'Chưa lấy được vị trí. Bạn có thể nhập tên địa điểm.';

  @override
  String get permissionLocation => 'Vị trí';

  @override
  String get permissionLocationWhy =>
      'Penny cần vị trí để tự ghi nơi bạn chi tiêu khi bạn tạo giao dịch. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get signInRunning => 'Đang đăng nhập…';

  @override
  String get signInCloudTitle => 'Bản sao trên đám mây';

  @override
  String get signInCloudBody =>
      'Tự đồng bộ 6 tiếng một lần. Mất máy vẫn còn dữ liệu.';

  @override
  String get signInDevicesTitle => 'Dùng trên nhiều máy';

  @override
  String get signInDevicesBody =>
      'Đăng nhập cùng tài khoản trên máy khác để thấy đủ dữ liệu.';

  @override
  String get signInLocalTitle => 'Dữ liệu vẫn nằm trên máy';

  @override
  String get signInLocalBody => 'Đăng xuất không xoá gì trên máy này.';

  @override
  String get signInOptional => 'Không đăng nhập vẫn dùng Penny bình thường.';

  @override
  String get quickNoteTitle => 'Ghi nhanh';

  @override
  String get quickNoteClear => 'Xoá lịch sử';

  @override
  String get quickNoteClearBody =>
      'Mọi tin nhắn trong đoạn chat này sẽ bị xoá. Giao dịch đã lưu vẫn giữ nguyên.';

  @override
  String get quickNoteInfo =>
      'Viết một câu như “cà phê 45k” hay “hôm qua grab 60k, ăn trưa 50k”. Penny đọc ra số tiền, ngày và danh mục, rồi mở ra để bạn sửa tiêu đề, danh mục và nguồn tiền.\n\nChỉ khi bạn bấm Lưu thì giao dịch mới được ghi. Câu bạn viết được giữ trong đoạn chat trên máy này, và được đồng bộ lên đám mây khi bạn đã đăng nhập, cho đến khi bạn xoá.\n\nBấm nút micrô để nói thay vì gõ. Máy tự nhận giọng nói khi có thể; nếu không, âm thanh được gửi cho Apple hoặc Google để nhận giúp. Penny không lưu âm thanh.\n\nCâu nào máy không tự đọc được thì có thể được gửi cho Gemini của Google; tắt trong Cài đặt → Dữ liệu.';

  @override
  String get quickNoteHint => 'Cà phê 45k';

  @override
  String get quickNoteEmptyTitle => 'Viết một câu, Penny điền giúp';

  @override
  String get quickNoteEmptyBody => 'Bạn xem lại rồi mới lưu.';

  @override
  String get quickNoteExampleOne => 'Phở 45k';

  @override
  String get quickNoteExampleTwo => 'Hôm qua grab 60k';

  @override
  String get quickNoteExampleThree => 'Lương 20tr';

  @override
  String get quickNoteSend => 'Gửi';

  @override
  String get quickNoteSpeak => 'Nói';

  @override
  String get quickNoteCancelSpeaking => 'Huỷ, bỏ phần vừa nói';

  @override
  String get quickNoteStopSpeaking => 'Dừng nghe';

  @override
  String get quickNoteListening => 'Đang nghe…';

  @override
  String get quickNoteHeardNothing => 'Penny chưa nghe thấy gì';

  @override
  String get quickNoteVoiceFailed => 'Chưa nghe được. Thử lại hoặc gõ tay nhé.';

  @override
  String get permissionVoice => 'Micrô và Nhận dạng lời nói';

  @override
  String get permissionVoiceWhy =>
      'Penny cần hai quyền này để đổi câu bạn đọc thành chữ ở Ghi nhanh. Bạn đã tắt quyền, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get quickNoteUnclear =>
      'Chưa rõ. Bạn viết kèm số tiền nhé, ví dụ “cà phê 45k”.';

  @override
  String get quickNoteReading => 'Đang đọc…';

  @override
  String get quickNoteSaved => 'Đã lưu';

  @override
  String get quickNoteCheckTitle => 'Kiểm tra giao dịch';

  @override
  String get quickNoteMore => 'Thêm chi tiết';

  @override
  String get quickNoteOpen => 'Xem';

  @override
  String get quickNoteAiTag => 'Penny AI';

  @override
  String get scanBillReading => 'Đang đọc hoá đơn…';

  @override
  String get scanBillNothing => 'Không đọc được hoá đơn. Bạn nhập tay nhé.';

  @override
  String get settingsAi => 'Nhờ Gemini đọc giúp';

  @override
  String get settingsAiInfo =>
      'Khi máy không tự đọc được, Penny có thể hỏi Gemini của Google.\n\nGửi đi: câu bạn viết hoặc tên giao dịch, ngày hôm nay và tên các danh mục. Khi quét hoá đơn thì gửi cả ảnh hoá đơn.\n\nKhông gửi: các giao dịch đã lưu, số dư và tài khoản.\n\nPenny dùng gói miễn phí, nên Google có thể dùng nội dung này để cải thiện sản phẩm và có thể có người đọc. Đừng gửi thông tin riêng tư. Google yêu cầu người dùng từ 18 tuổi.\n\nTắt đi thì Penny vẫn đọc ngay trên máy.';

  @override
  String get onboardingRecordBodyAndroid =>
      'Nhập tay, hoặc viết một câu như “cà phê 45k” để Penny tự điền.';

  @override
  String get settingsBiometricAndroid => 'Khoá bằng vân tay hoặc mã PIN';

  @override
  String get exportWhereHintAndroid =>
      'Chọn nơi lưu hoặc gửi: Drive, Gmail, Zalo…';

  @override
  String permissionStepPickAndroid(String name) {
    return 'Chọn Quyền, rồi chọn $name';
  }

  @override
  String get permissionStepTurnOnAndroid => 'Chọn Cho phép, rồi quay lại Penny';

  @override
  String get syncNeedsUnlockAndroid => 'Cần xác nhận vân tay để đồng bộ tiếp';

  @override
  String get permissionVoiceAndroid => 'Micrô';

  @override
  String get permissionVoiceWhyAndroid =>
      'Penny cần quyền này để đổi câu bạn đọc thành chữ ở Ghi nhanh. Bạn đã tắt quyền, nên chỉ bật lại được trong Cài đặt.';
}
