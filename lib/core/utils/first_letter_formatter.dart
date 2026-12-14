import 'package:flutter/services.dart';

/// Capital first letter as the text is typed, on any keyboard: "milk tea" becomes "Milk tea"; the rest is left as typed.
class FirstLetterUpperFormatter extends TextInputFormatter {
  const FirstLetterUpperFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final String text = newValue.text;

    if (text.isEmpty) return newValue;
    final String first = text[0];
    final String upper = first.toUpperCase();

    // Only a one-for-one swap, so the cursor and selection stay where they are.
    if (upper == first || upper.length != first.length) return newValue;

    return newValue.copyWith(text: upper + text.substring(1));
  }
}
