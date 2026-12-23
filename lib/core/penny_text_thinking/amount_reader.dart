import '../constants/vietnamese_text.dart';
import '../utils/amount_input_formatter.dart';
import 'not_money.dart';
import 'number_words.dart';
import 'spans.dart';
import 'text_fold.dart';

/// Vietnamese amounts as people write them, in whole dong: figures here, words by [NumberWords], what is no amount by [NotMoney].
abstract final class AmountReader {
  static const int _thousand = 1000;
  static const int _hundredThousand = 100000;
  static const int _million = 1000000;

  /// A bare figure under this is a count ("2 ly"), not money.
  static const int _leastBare = 1000;

  /// "2 trieu ruoi", "1tr2", "1 trieu 200k", "1,5tr".
  static final RegExp _millions = RegExp(
    '${Spans.start}(\\d+(?:[.,]\\d{1,3})?)\\s*(?:${VietnameseText.noteMillion})(?:\\s*(\\d{1,3})\\s*(?:${VietnameseText.noteThousand})|(\\d{1,3})|\\s+(${VietnameseText.noteHalf})|\\s+(\\d)(?=\\s*(?:\$|[,;.+])))?${Spans.end}',
  );

  /// "5 tram nghin", "2 tram ruoi".
  static final RegExp _hundreds = RegExp('${Spans.start}(\\d)\\s*${VietnameseText.noteHundred}(?:\\s+(${VietnameseText.noteHalf}))?(?:\\s*(?:${VietnameseText.noteThousand}))?${Spans.end}');

  /// "45k", "45 nghin", "1.200k", "45,5k", "45k5".
  static final RegExp _thousands = RegExp('${Spans.start}(\\d{1,3}(?:[.,]\\d{3})+|\\d+(?:[.,]\\d{1,2})?)\\s*(?:${VietnameseText.noteThousand})(\\d)?${Spans.end}');

  /// "45.000", "45000", "45.000d", "500d".
  static final RegExp _plain = RegExp('${Spans.start}(\\d{1,3}(?:[.,]\\d{3})+|\\d+)(\\s*(?:${VietnameseText.noteCurrency}))?${Spans.end}(?!\\s*$unit${Spans.end})');

  /// "3M", "1,2M": the capital alone, since "3m" is a length. Read off the text itself, not the folded one.
  static final RegExp _capitalMillions = RegExp(r'(?<![\p{L}\d.,/])(\d+(?:[.,]\d{1,3})?)\s?M(?![\p{L}\d])', unicode: true);

  /// The words that make a figure thousands, hundreds of thousands or millions.
  static const String unit = '(?:${VietnameseText.noteThousand}|${VietnameseText.noteMillion}|${VietnameseText.noteHundred}|${VietnameseText.noteOtherUnits})';
  static final RegExp _currency = RegExp('^\\s*(?:${VietnameseText.noteCurrency})${Spans.end}');
  static final RegExp _grouping = RegExp(r'[.,]');
  static final RegExp _grouped = RegExp(r'^\d{1,3}(?:[.,]\d{3})+$');
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _nextWord = RegExp(r'^\s*(\$|\p{L}+)', unicode: true);
  static final RegExp _dollarBefore = RegExp(r'\$\s*$');

  /// Whether [text] may name an amount at all, in figures or in words. Without either no reader, AI included, can find one.
  static bool mayHold(String text) => _digit.hasMatch(text) || TextFold.foldedWords(text).any(VietnameseText.noteNumberWords.contains);

  /// Every amount in [folded], in its order; [text] is the same with its accents.
  static List<Found<int>> find(String folded, String text, {required bool plain}) {
    final String kept = Spans.blank(folded, NotMoney.find(folded));
    final List<Found<int>> written = NumberWords.find(Spans.mask(text, kept), plain: plain);
    final List<Found<int>> found = written.where((Found<int> w) => w.value > 0 && w.value <= AmountInputFormatter.maxAmount).toList();
    String rest = Spans.blank(kept, written);

    void take(RegExp pattern, int? Function(RegExpMatch match) read) {
      for (final RegExpMatch match in pattern.allMatches(rest)) {
        final int? value = read(match);

        if (value != null && value > 0 && value <= AmountInputFormatter.maxAmount) found.add((value: value, start: match.start, end: match.end));
      }
      rest = Spans.blank(rest, found);
    }

    take(_millions, (RegExpMatch m) {
      final double whole = _decimal(m[1]!) * _million;
      final int tail = switch ((m[2], m[3] ?? m[5], m[4])) {
        (final String thousands, _, _) => int.parse(thousands) * _thousand,
        // "1tr2" and "1tr25" read on as decimals: 1.2 and 1.25 million.
        (_, final String digits, _) => int.parse(digits.padRight(3, '0')) * _thousand,
        (_, _, final String _) => _million ~/ 2,
        _ => 0,
      };

      return whole.round() + tail;
    });
    take(_hundreds, (RegExpMatch m) => int.parse(m[1]!) * _hundredThousand + (m[2] == null ? 0 : _hundredThousand ~/ 2));
    take(_thousands, (RegExpMatch m) => (_decimal(m[1]!) * _thousand).round() + (m[2] == null ? 0 : int.parse(m[2]!) * _thousand ~/ 10));
    take(_plain, (RegExpMatch m) {
      final String digits = m[1]!.replaceAll(_grouping, '');

      // A phone number or a code starts with 0.
      if (digits.startsWith('0')) return null;
      final int? value = int.tryParse(digits);

      return value != null && (value >= _leastBare || m[2] != null) ? value : null;
    });

    // Only when nothing else is an amount: "3M" is also a brand of tape.
    if (found.isEmpty) {
      for (final RegExpMatch m in _capitalMillions.allMatches(Spans.mask(text, rest))) {
        final int value = (_decimal(m[1]!) * _million).round();

        if (value > 0 && value <= AmountInputFormatter.maxAmount) found.add((value: value, start: m.start, end: m.end));
      }
    }

    return <Found<int>>[
      for (final Found<int> f in found)
        if (!_isForeign(text, f)) _withCurrency(folded, f),
    ]..sort((Found<int> a, Found<int> b) => a.start.compareTo(b.start));
  }

  /// "3 nghin do", "\$1000": no rate is known here, so it is no amount.
  static bool _isForeign(String text, Found<int> amount) {
    final String? next = _nextWord.firstMatch(text.substring(amount.end))?[1];

    return next == r'$' || (next != null && VietnameseText.noteForeign.contains(next.toLowerCase())) || _dollarBefore.hasMatch(text.substring(0, amount.start));
  }

  /// "nam muoi nghin dong": the currency is part of the amount, not of the title.
  static Found<int> _withCurrency(String folded, Found<int> amount) {
    final RegExpMatch? currency = _currency.firstMatch(folded.substring(amount.end));

    return currency == null ? amount : (value: amount.value, start: amount.start, end: amount.end + currency.end);
  }

  /// "1,5" is a decimal, "1.200" a grouped whole.
  static double _decimal(String figure) => _grouped.hasMatch(figure) ? double.parse(figure.replaceAll(_grouping, '')) : double.parse(figure.replaceAll(',', '.'));
}
