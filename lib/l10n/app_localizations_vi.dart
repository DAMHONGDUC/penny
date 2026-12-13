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
  String get commonBack => 'Quay lại';

  @override
  String get commonFailed => 'Chưa xong. Thử lại.';

  @override
  String get currencySuffix => 'đ';

  @override
  String get storageLocalTitle => 'Dữ liệu trên máy';

  @override
  String get storageSignInTitle => 'Đăng nhập để đồng bộ';

  @override
  String get storageSignInBody =>
      'Dữ liệu lưu trong tài khoản của bạn và mở được trên máy khác.';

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
  String get homeRemaining => 'CÒN LẠI THÁNG NÀY';

  @override
  String get homeIncome => 'Thu';

  @override
  String get homeSpent => 'Chi';

  @override
  String get homeSaved => 'Để dành';

  @override
  String get homeCard => 'Trả thẻ';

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
  String get addAmountLabel => 'SỐ TIỀN';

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
  String get addNote => 'Ghi chú';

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
  String get catToneHeader => 'MÀU';

  @override
  String catToneLabel(int index) {
    return 'Màu $index';
  }

  @override
  String get catScopeHeader => 'ÁP DỤNG';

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
  String get statsSpent => 'ĐÃ CHI';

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
  String get settingsStorageBody =>
      'Sao lưu thành file mã hoá, cất ở nơi bạn chọn';

  @override
  String get settingsBackup => 'Sao lưu';

  @override
  String get settingsRestore => 'Khôi phục';

  @override
  String get settingsSecurity => 'BẢO MẬT';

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
      'Mọi giao dịch trên máy này sẽ mất và không khôi phục được, trừ khi bạn có bản sao lưu.';

  @override
  String get deleteAllConfirm => 'Xoá hết';

  @override
  String get deleteAllDone => 'Đã xoá toàn bộ dữ liệu';

  @override
  String get settingsAccount => 'TÀI KHOẢN';

  @override
  String get settingsDeleteAccount => 'Xoá tài khoản';

  @override
  String get deleteAccountTitle => 'Xoá tài khoản?';

  @override
  String get deleteAccountBody =>
      'Tài khoản và mọi dữ liệu trên cloud sẽ bị xoá vĩnh viễn. Bạn cần đăng nhập lại một lần để xác nhận.';

  @override
  String get deleteAccountConfirm => 'Xoá vĩnh viễn';

  @override
  String get deleteAccountDone => 'Đã xoá tài khoản';

  @override
  String get deleteAccountWrong => 'Hãy đăng nhập đúng tài khoản cần xoá.';

  @override
  String get backupPasswordTitle => 'Đặt mật khẩu cho bản sao lưu';

  @override
  String get backupPasswordBody =>
      'Cần mật khẩu này để khôi phục. Penny không lưu lại và không lấy lại được.';

  @override
  String get backupPasswordHint => 'Mật khẩu (ít nhất 8 ký tự)';

  @override
  String get backupPasswordShort => 'Cần ít nhất 8 ký tự';

  @override
  String get backupExport => 'Tạo bản sao lưu';

  @override
  String get restorePasswordTitle => 'Nhập mật khẩu bản sao lưu';

  @override
  String get restoreWarning =>
      'Dữ liệu hiện tại trên máy sẽ được thay bằng dữ liệu trong bản sao lưu.';

  @override
  String get backupDone => 'Đã tạo bản sao lưu';

  @override
  String restoreDone(int count) {
    return 'Đã khôi phục $count giao dịch';
  }

  @override
  String get backupWrongPassword => 'Sai mật khẩu';

  @override
  String get backupInvalid => 'Tệp này không phải bản sao lưu Penny';

  @override
  String get backupFailed => 'Chưa xong. Thử lại.';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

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
  String get accountTitle => 'Sao lưu & đồng bộ';

  @override
  String get accountSignedOutBody =>
      'Dữ liệu luôn nằm trên máy. Đăng nhập Google hoặc Apple để tự sao lưu, đồng bộ và dùng trên máy khác.';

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
  String get qrOneTime =>
      'Mã này chỉ dùng cho một lần thanh toán nên không lưu làm hoá đơn cố định được';

  @override
  String get fixedBillsTitle => 'Hoá đơn cố định';

  @override
  String get fixedBillsEmpty =>
      'Lưu mã QR tiền nhà, điện, nước để trả nhanh mỗi tháng';

  @override
  String get fixedBillAdd => 'Thêm hoá đơn cố định';

  @override
  String get fixedBillEditTitle => 'Sửa hoá đơn cố định';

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
  String get fixedBillAmountMode => 'SỐ TIỀN';

  @override
  String get amountFixed => 'Cố định';

  @override
  String get amountLast => 'Như lần trước';

  @override
  String get amountAsk => 'Hỏi mỗi lần';

  @override
  String get fixedBillDeadline => 'HẠN TRẢ';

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
  String get fixedBillRemind => 'NHẮC NHỞ';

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
  String get fixedBillNeedQr => 'Cần mã QR và tên';

  @override
  String get fixedBillDeleteTitle => 'Xoá hoá đơn cố định?';

  @override
  String get fixedBillDeleteBody => 'Các giao dịch đã trả vẫn giữ nguyên.';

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
  String get fixedBillSaved => 'Đã lưu hoá đơn cố định';

  @override
  String get confirmTitle => 'Xác nhận thanh toán';

  @override
  String get confirmTo => 'Chuyển đến';

  @override
  String confirmPayButton(String bank) {
    return 'Lưu & mở $bank';
  }

  @override
  String get confirmPayNoBank => 'Lưu & mở ngân hàng';

  @override
  String get confirmFixedSwitch => 'Hoá đơn cố định';

  @override
  String get confirmRemoveFixedTitle => 'Bỏ hoá đơn cố định này?';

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
  String get pendingHeader => 'CẦN XÁC NHẬN';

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
  String get budgetAmount => 'MỖI NGÀY';

  @override
  String get budgetCustomHint => 'Số khác';

  @override
  String get budgetAlerts => 'CẢNH BÁO';

  @override
  String get budgetNotify => 'Thông báo ngân sách ngày';

  @override
  String get budgetAlert80 => 'Khi dùng 80%';

  @override
  String get budgetAlertOver => 'Khi dùng 100%';

  @override
  String get budgetHideAmounts => 'Ẩn số tiền trên màn hình khoá';

  @override
  String get budgetExcluded => 'KHÔNG TÍNH VÀO NGÂN SÁCH';

  @override
  String get budgetOff => 'Xoá ngân sách ngày';

  @override
  String get budgetHomeToday => 'Hôm nay';

  @override
  String budgetHomeValue(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String get budgetHomeSet => 'Đặt ngân sách ngày';

  @override
  String get budgetNotice80Hidden => 'Đã dùng 80% ngân sách hôm nay';

  @override
  String get budgetNoticeOverHidden =>
      'Đã chạm ngân sách hôm nay — mở Penny để xem';

  @override
  String budgetNotice80(String spent, String limit) {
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
      'Giữ và kéo để đổi thứ tự. Thay đổi áp dụng từ tháng này.';

  @override
  String get categoriesRestore => 'Khôi phục mặc định';

  @override
  String get categoriesRestoreBody =>
      'Hiện lại mọi danh mục và trả tên, biểu tượng mặc định.';

  @override
  String get categoriesHidden => 'Đã ẩn';

  @override
  String get categoriesShow => 'Hiện';

  @override
  String get categoriesHide => 'Ẩn';

  @override
  String get detailTitle => 'Chi tiết';

  @override
  String get detailBill => 'HOÁ ĐƠN';

  @override
  String get detailAddPhoto => 'Thêm ảnh hoá đơn';

  @override
  String get detailCamera => 'Chụp ảnh';

  @override
  String get detailLibrary => 'Chọn từ thư viện';

  @override
  String get detailReplace => 'Thay ảnh';

  @override
  String get detailRemovePhoto => 'Xoá ảnh';

  @override
  String get detailDeleteTitle => 'Xoá giao dịch?';

  @override
  String get detailDeleteBody =>
      'Ảnh hoá đơn của giao dịch cũng bị xoá khỏi Penny.';

  @override
  String get detailWallet => 'Nguồn tiền';

  @override
  String get detailCategory => 'Danh mục';

  @override
  String get detailWhen => 'Thời gian';

  @override
  String get detailNote => 'Ghi chú';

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
  String get exportRange => 'KHOẢNG THỜI GIAN';

  @override
  String get rangeThisMonth => 'Tháng này';

  @override
  String get rangeLastMonth => 'Tháng trước';

  @override
  String get rangeThreeMonths => '3 tháng';

  @override
  String get rangeThisYear => 'Năm nay';

  @override
  String get exportFormat => 'ĐỊNH DẠNG';

  @override
  String get exportWarning =>
      'Tệp CSV và PDF không được mã hoá. Ai có tệp đều đọc được. Để chuyển máy, dùng Sao lưu.';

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
  String get settingsData => 'DỮ LIỆU';

  @override
  String get settingsManage => 'QUẢN LÝ';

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
  String get homeQuickManual => 'Nhập tay';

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
  String budgetHomeLeft(String amount) {
    return 'Ngân sách ngày · còn $amount';
  }

  @override
  String budgetHomeOver(String amount) {
    return 'Ngân sách ngày · vượt $amount';
  }

  @override
  String get txList => 'Danh sách';

  @override
  String get txBills => 'Hoá đơn';

  @override
  String txMonthBills(String month, int count) {
    return '$month · $count HOÁ ĐƠN';
  }

  @override
  String get pendingTitle => 'Cần xác nhận';

  @override
  String get pendingShareHint =>
      'Chụp màn hình biên lai trong app ngân hàng, rồi bấm Khớp bằng biên lai';

  @override
  String get settingsLastBackup => 'Sao lưu gần nhất';

  @override
  String get settingsLastBackupNever => 'Chưa sao lưu lần nào';

  @override
  String settingsLastBackupAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ngày trước',
      one: 'Hôm qua',
      zero: 'Hôm nay',
    );
    return '$_temp0';
  }

  @override
  String get budgetDailyMax => 'MỖI NGÀY TỐI ĐA';

  @override
  String budgetChipThousand(int n) {
    return '${n}k';
  }

  @override
  String budgetChipMillion(int n) {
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
  String get exportBackupTitle => 'Sao lưu đầy đủ (.penny)';

  @override
  String get exportBackupBody => 'Mã hoá bằng mật khẩu, nhập lại được';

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
  String get fixedBillSaveNew => 'Lưu hoá đơn cố định';

  @override
  String get fixedBillDeleteLink => 'Xoá QR này';

  @override
  String get detailDeleteLink => 'Xoá giao dịch';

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
  String get detailEditHint => 'Chạm vào từng dòng để sửa';

  @override
  String get detailNoNote => 'Chưa có';

  @override
  String get editAmountTitle => 'Sửa số tiền';

  @override
  String get editCategoryTitle => 'Đổi danh mục';

  @override
  String get editWalletTitle => 'Đổi nguồn tiền';

  @override
  String get editWhenTitle => 'Đổi thời gian';

  @override
  String get editNoteTitle => 'Sửa ghi chú';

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
  String get homeQuickFixedBills => 'Bill cố định';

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
  String get applePayAddShortcut => 'Thêm phím tắt';

  @override
  String get applePayQuick1 =>
      'Bấm Thêm phím tắt, rồi bấm Thêm trong app Phím tắt.';

  @override
  String get applePayQuick2 =>
      'Bật tự chạy: tab Tự động hoá → + → Giao dịch → chọn thẻ → Chạy ngay → chọn phím tắt Ghi vào Penny.';

  @override
  String get applePayOpenShortcuts => 'Mở app Phím tắt';

  @override
  String get applePaySteps => 'Cài thủ công';

  @override
  String get applePayStep1 => 'Mở app Phím tắt, chọn tab Tự động hoá, bấm +.';

  @override
  String get applePayStep2 =>
      'Chọn Giao dịch, chọn thẻ Apple Pay của bạn, chọn Chạy ngay, rồi bấm Tiếp.';

  @override
  String get applePayStep3 => 'Chọn Tác vụ trống mới, thêm tác vụ Mở URL.';

  @override
  String get applePayStep4 =>
      'Dán link bên dưới vào ô URL. Thay AMOUNT bằng biến Số tiền, MERCHANT bằng biến Người bán.';

  @override
  String get applePayStep5 =>
      'Bấm Xong. Lần trả tiền tiếp theo, Penny sẽ tự mở.';

  @override
  String get applePayLink => 'Link để dán';

  @override
  String get applePayCopy => 'Sao chép link';

  @override
  String get applePayCopied => 'Đã chép link';

  @override
  String get applePayTry => 'Thử ngay';

  @override
  String get applePayLimits =>
      'Cần iOS 17 trở lên. Chỉ chạy khi chạm thẻ Apple Pay ở quầy thanh toán.';

  @override
  String get categoryMore => 'Khác';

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
    return 'CÒN LẠI $month';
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
      'Nhập tay, chụp hoá đơn, hoặc để Apple Pay gửi số tiền sang Penny.';

  @override
  String get onboardingQrTitle => 'Quét QR, trả tiền nhanh';

  @override
  String get onboardingQrBody =>
      'Quét mã QR thanh toán: Penny ghi sẵn khoản chi rồi mở app ngân hàng cho bạn.';

  @override
  String get onboardingInsightTitle => 'Biết tiền đi đâu';

  @override
  String get onboardingInsightBody =>
      'Ngân sách ngày, bill cố định có nhắc hạn, và biểu đồ theo ngày, tháng, năm.';

  @override
  String onboardingPage(int page, int total) {
    return 'Trang $page trên $total';
  }

  @override
  String get settingsOsBackup => 'Đưa vào bản sao lưu iPhone';

  @override
  String get settingsOsBackupBody =>
      'Tắt: dữ liệu chỉ nằm trên máy và trong file .penny bạn tự tạo.';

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
  String get settingsBillAlbumBody =>
      'Ảnh trong album thuộc thư viện Ảnh, iCloud Ảnh có thể tải lên.';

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
  String get homeQuickPayments => 'Thanh toán';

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
  String get confirmAmountFromCode => 'Số tiền có sẵn trong mã QR';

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
      'Penny cần quyền thông báo để nhắc hạn trả hoá đơn cố định và báo khi chạm ngân sách ngày. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get permissionCameraWhy =>
      'Penny cần camera để quét mã QR thanh toán và chụp ảnh hoá đơn. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

  @override
  String get permissionPhotosWhy =>
      'Penny cần quyền Ảnh để lưu ảnh mã QR và ảnh hoá đơn. Bạn đã tắt quyền này, nên chỉ bật lại được trong Cài đặt.';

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
}
