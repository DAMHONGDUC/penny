import '../../../core/constants/vietnamese_text.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/penny_text_thinking/penny_text_thinking.dart';
import 'bill_reading.dart';

/// Reads a shop bill's text lines on the phone: the total from its label, the day, and the shop from the heading.
abstract final class BillParser {
  static final RegExp _figure = RegExp(r'(?<![\d.,])(\d{1,3}(?:[.,\s]\d{3})+|\d{4,9})(?:[.,]00)?(?![\d%])');
  static final RegExp _loneFigure = RegExp(r'^[\s:=]*(?:\d{1,3}(?:[.,\s]\d{3})+|\d{4,9})(?:[.,]00)?\s*(?:' '${VietnameseText.noteCurrency}' r')?\s*$');
  static final RegExp _digits = RegExp(r'[^0-9]');
  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);

  /// The shop's name stands in the first lines.
  static const int _headingLines = 4;
  static const int _leastLetters = 3;

  static BillReading parse(List<String> lines, DateTime now) {
    final List<String> folded = lines.map(TextFold.fold).toList();
    final int? total = _total(lines, folded);
    final DateTime? at = SpendingText.printedDate(lines);

    // Without a total it may be any picture with text: its first line is no shop.
    return BillReading(total: total, shop: total == null ? '' : _shop(lines, folded), at: at == null || at.isAfter(now) ? null : at);
  }

  /// The figure of the most certain label; the last such line, as a bill adds up downwards.
  static int? _total(List<String> lines, List<String> folded) {
    for (final String label in VietnameseText.billTotals) {
      for (int i = lines.length - 1; i >= 0; i--) {
        if (!folded[i].contains(label) || VietnameseText.billNotTotals.any(folded[i].contains)) continue;
        // The figure column can be read as a line of its own, under the label.
        final int? amount = _last(lines[i]) ?? (i + 1 < lines.length && _loneFigure.hasMatch(folded[i + 1]) ? _last(lines[i + 1]) : null);

        if (amount != null) return amount;
      }
    }

    return null;
  }

  static int? _last(String line) {
    final String? figure = _figure.allMatches(line).lastOrNull?.group(1);
    final int? amount = figure == null ? null : int.tryParse(figure.replaceAll(_digits, ''));

    return amount == null || amount <= 0 || amount > AmountInputFormatter.maxAmount ? null : amount;
  }

  static String _shop(List<String> lines, List<String> folded) {
    for (int i = 0; i < lines.length && i < _headingLines; i++) {
      final int letters = _letter.allMatches(lines[i]).length;

      if (letters < _leastLetters || lines[i].replaceAll(_digits, '').length >= letters) continue;
      if (!VietnameseText.billHeadings.any(folded[i].contains)) return lines[i].trim();
    }

    return '';
  }
}
