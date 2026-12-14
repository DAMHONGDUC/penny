import 'package:flutter/services.dart';

import 'money_utils.dart';

/// Keeps an amount field grouped as the user types ("85000" → "85.000"), cursor at the end, and at most [maxAmount].
final class AmountInputFormatter extends TextInputFormatter {
  /// 999.999.999 VND: the most any amount field accepts (owner's rule); a keystroke past it is refused.
  static const int maxAmount = 999999999;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) return TextEditingValue.empty;
    // A pasted run of digits can be past what an int holds; it is past the cap too.
    final int? amount = int.tryParse(digits);

    if (amount == null || amount > maxAmount) return oldValue;
    final String text = MoneyUtils.format(amount);

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
