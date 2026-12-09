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
  String get storageTitle => 'Dữ liệu của bạn lưu ở đâu?';

  @override
  String get storageSubtitle => 'Bạn có thể đổi lại sau trong Cài đặt.';

  @override
  String get storageLocalTitle => 'Chỉ trên máy này';

  @override
  String get storageLocalBody =>
      'Không cần tài khoản. Dữ liệu không rời máy; nhớ sao lưu định kỳ.';

  @override
  String get storageCloudTitle => 'Đồng bộ đám mây';

  @override
  String get storageCloudBody =>
      'Đăng nhập Google hoặc Apple, dùng trên nhiều máy.';

  @override
  String get storageCloudSoon => 'Sắp có';

  @override
  String get storageContinue => 'Tiếp tục';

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
  String get addWallet => 'Ví';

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
  String get settingsStorageBody => 'Không đồng bộ lên cloud';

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
  String get deleteAllTitle => 'Xoá toàn bộ dữ liệu?';

  @override
  String get deleteAllBody =>
      'Mọi giao dịch trên máy này sẽ mất và không khôi phục được, trừ khi bạn có bản sao lưu.';

  @override
  String get deleteAllConfirm => 'Xoá hết';

  @override
  String get deleteAllDone => 'Đã xoá toàn bộ dữ liệu';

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
}
