import '../constants/vietnamese_text.dart';
import 'spans.dart';

/// Figures that are never an amount: phone numbers, codes, addresses, years, percentages and measures.
/// The kinds to look for follow vietnormalizer (MIT).
abstract final class NotMoney {
  static const String _money = '(?!\\s*(?:${VietnameseText.noteThousand}|${VietnameseText.noteMillion}|${VietnameseText.noteHundred}|${VietnameseText.noteCurrency})${Spans.end})';

  static final List<RegExp> _patterns = <RegExp>[
    RegExp(r'(?<![\d.,])(?:\+84|0)[ .-]?\d(?:[ .-]?\d){7,9}(?!\d)'),
    // Hotlines; "19000000" is still nineteen million.
    RegExp(r'(?<![\d.,])1[89]00[ .]?(?!0+(?!\d))\d{4}(?:\d{2})?(?![\d.,]*\d)'),
    RegExp('${Spans.start}(?:${VietnameseText.noteCodeLabels})\\s*:?\\s*\\d+(?:[.-]\\d+)*(?!\\d)$_money'),
    RegExp('${Spans.start}(?:${VietnameseText.notePlaceLabels})\\s+\\d{1,4}(?![\\d.,]*\\d)$_money'),
    RegExp('${Spans.start}(?:${VietnameseText.noteYearLabels})\\s+(?:19|20)\\d{2}(?![\\d.,]*\\d)$_money'),
    RegExp('${Spans.start}\\d{1,4}(?:/\\d{1,4})+(?!\\d)$_money'),
    RegExp('${Spans.start}\\d[\\d.,]*\\s*(?:(?:${VietnameseText.noteHundred})\\s*)?(?:${VietnameseText.noteMeasures})${Spans.end}'),
  ];

  static List<Found<bool>> find(String folded) => <Found<bool>>[
    for (final RegExp pattern in _patterns)
      for (final RegExpMatch m in pattern.allMatches(folded)) (value: true, start: m.start, end: m.end),
  ];
}
