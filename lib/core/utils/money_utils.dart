import 'package:intl/intl.dart';

/// Amounts are whole đồng stored as int; formatting uses Vietnamese grouping ("1.250.000").
final class MoneyUtils {
  static final NumberFormat _grouped = NumberFormat.decimalPattern('vi_VN');

  static String format(int amount) => _grouped.format(amount);

  /// "−85.000" / "+18.000.000"; the minus is U+2212 so it lines up with tabular figures.
  static String signed(int amount, {required bool isIncome}) => '${isIncome ? '+' : '−'}${format(amount)}';

  /// Reads what the user typed, ignoring grouping dots and spaces; null when there is no digit.
  static int? parse(String text) {
    final String digits = text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) return null;

    return int.tryParse(digits);
  }

  /// Reads an amount as Wallet hands it to Shortcuts ("₫314.000", "314,000.00 VND"); drops a 1–2 digit decimal tail.
  static int? parseWallet(String text) {
    final String kept = text.replaceAll(RegExp(r'[^0-9.,]'), '');
    final RegExpMatch? decimals = RegExp(r'[.,]\d{1,2}$').firstMatch(kept);

    return parse(decimals == null ? kept : kept.substring(0, decimals.start));
  }
}
