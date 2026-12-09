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
}
