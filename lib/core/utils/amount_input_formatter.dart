import 'package:flutter/services.dart';

import 'money_utils.dart';

/// Keeps an amount field grouped as the user types ("85000" → "85.000"), cursor at the end.
final class AmountInputFormatter extends TextInputFormatter {
  /// 999 tỷ: past this an int amount stops being a plausible personal transaction.
  static const int maxDigits = 12;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > maxDigits) return oldValue;

    final String text = MoneyUtils.format(int.parse(digits));

    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
