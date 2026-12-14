import '../../../core/constants/vietnamese_text.dart';
import 'parsed_receipt.dart';

/// Reads amount, time and transaction code out of a bank receipt's text lines (Vietcombank, Techcombank, MB and alike).
abstract final class ReceiptParser {
  static final RegExp _money = RegExp('$_figure\\s*(?:${VietnameseText.receiptCurrency})', caseSensitive: false);
  static const String _figure = r'(\d{1,3}(?:[.,]\d{3})+|\d{4,12})';
  static final RegExp _grouped = RegExp(r'\d{1,3}(?:[.,]\d{3})+');
  static final RegExp _amountLabel = RegExp(VietnameseText.receiptAmountLabel, caseSensitive: false);
  static final RegExp _date = RegExp(r'(\d{1,2})/(\d{1,2})/(\d{4})');
  static final RegExp _time = RegExp(r'(\d{1,2}):(\d{2})(?::(\d{2}))?');
  static final RegExp _codeLabel = RegExp(VietnameseText.receiptCodeLabel, caseSensitive: false);
  static final RegExp _code = RegExp(r'[A-Z0-9]{6,}');
  static final RegExp _separators = RegExp(r'[.,]');

  static const Map<String, List<String>> _banks = <String, List<String>>{
    'vcb': <String>['vietcombank', 'vcb'],
    'tcb': <String>['techcombank'],
    'mb': VietnameseText.receiptMbBank,
  };

  static ParsedReceipt parse(List<String> lines) {
    final String all = lines.join('\n').toLowerCase();
    final String bank = _banks.entries.where((MapEntry<String, List<String>> entry) => entry.value.any(all.contains)).firstOrNull?.key ?? 'bank';

    return ParsedReceipt(bank: bank, amount: _amount(lines), time: _when(lines), code: _transactionCode(lines));
  }

  /// A labelled amount first ("Amount"), else the first figure followed by VND or the dong sign.
  static int? _amount(List<String> lines) {
    for (final (int index, String line) in lines.indexed) {
      if (!_amountLabel.hasMatch(line)) continue;
      final String? figure = _grouped.firstMatch(line)?.group(0) ?? (index + 1 < lines.length ? _grouped.firstMatch(lines[index + 1])?.group(0) : null);

      if (figure != null) return int.parse(figure.replaceAll(_separators, ''));
    }
    for (final String line in lines) {
      final String? figure = _money.firstMatch(line)?.group(1);

      if (figure != null) return int.parse(figure.replaceAll(_separators, ''));
    }

    return null;
  }

  /// The first date, with the time on its line or, failing that, the first time anywhere.
  static DateTime? _when(List<String> lines) {
    final String? dateLine = lines.where(_date.hasMatch).firstOrNull;

    if (dateLine == null) return null;
    final RegExpMatch date = _date.firstMatch(dateLine)!;
    final RegExpMatch? time = _time.firstMatch(dateLine) ?? lines.map(_time.firstMatch).whereType<RegExpMatch>().firstOrNull;

    return DateTime(
      int.parse(date.group(3)!),
      int.parse(date.group(2)!),
      int.parse(date.group(1)!),
      time == null ? 0 : int.parse(time.group(1)!),
      time == null ? 0 : int.parse(time.group(2)!),
      time?.group(3) == null ? 0 : int.parse(time!.group(3)!),
    );
  }

  /// The token after a code label, on its line or the next.
  static String? _transactionCode(List<String> lines) {
    for (final (int index, String line) in lines.indexed) {
      final RegExpMatch? label = _codeLabel.firstMatch(line);

      if (label == null) continue;
      final String? same = _code.firstMatch(line.substring(label.end).toUpperCase())?.group(0);

      if (same != null) return same;
      if (index + 1 < lines.length) return _code.firstMatch(lines[index + 1].toUpperCase())?.group(0);
    }

    return null;
  }
}
