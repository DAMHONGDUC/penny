import '../constants/vietnamese_text.dart';
import 'accents.dart';
import 'amount_reader.dart';
import 'day_part.dart';
import 'spans.dart';

/// An hour as said; [part] is null when nothing right after it says which half of the day.
typedef SaidTime = ({int hour, int minute, DayPart? part});

/// The hour said in a sentence: "luc 7h30", "8 gio toi", "3 gio ruoi chieu", "11 gio kem 15". The forms follow Duckling and chrono.
abstract final class ClockReader {
  static final String _count = '\\d{1,2}|${Accents.pattern(VietnameseText.noteCounts.keys)}';
  static final RegExp _clock = RegExp(
    '${Spans.start}(?<lead>${VietnameseText.noteAt}\\s+)?(?<hour>$_count)\\s*(?<unit>${VietnameseText.noteHour}|:)'
    '(?:\\s*(?<minute>\\d{2})(?![.,]\\d)(?!\\s*${AmountReader.unit}${Spans.end})|\\s*(?<half>${VietnameseText.noteHalf})|\\s*${VietnameseText.noteLess}\\s+(?<less>\\d{1,2}))?'
    '(?:\\s*${VietnameseText.noteMinute})?(?:\\s*(?<part>${DayPart.pattern}))?${Spans.end}',
  );
  static final RegExp _dayGoesOn = RegExp('^\\s+(?:${VietnameseText.notePartOfDay})${Spans.end}');

  /// Every hour in [folded]; [text] is the same with its accents. "Gui xe 2 gio" is how long, not when, and is left alone.
  static List<Found<SaidTime>> find(String folded, String text, {required bool plain}) => <Found<SaidTime>>[
    for (final RegExpMatch m in _clock.allMatches(folded)) ?_time(m, folded, text, plain: plain),
  ];

  static Found<SaidTime>? _time(RegExpMatch m, String folded, String text, {required bool plain}) {
    final String said = m.namedGroup('hour')!;
    final int hourAt = m.start + (m.namedGroup('lead')?.length ?? 0);
    final int? hour = int.tryParse(said) ?? Accents.of(VietnameseText.noteCounts, text.substring(hourAt, hourAt + said.length), plain: plain);
    final int? less = int.tryParse(m.namedGroup('less') ?? '');
    final int minute = int.tryParse(m.namedGroup('minute') ?? '') ?? (m.namedGroup('half') == null ? 0 : 30);
    final String word = m.namedGroup('part') ?? '';
    final int partAt = m.end - word.length;
    final DayPart? part = word.isEmpty ? null : DayPart.of(text.substring(partAt, m.end), plain: plain);
    final bool minuted = m.namedGroup('minute') != null;

    if (hour == null || hour > 23 || minute > 59 || (less ?? 0) > 59) return null;
    if (m.namedGroup('unit') == VietnameseText.noteHourShort && !minuted) return null;
    if (m.namedGroup('lead') == null && !minuted && less == null && part == null) return null;
    // "8h toi qua": the evening belongs to the day's words, which still need it.
    final int end = word.isNotEmpty && (part == null || _dayGoesOn.hasMatch(folded.substring(m.end))) ? partAt : m.end;
    final int minutes = (hour * 60 + minute - (less ?? 0)) % Duration.minutesPerDay;

    return (value: (hour: minutes ~/ 60, minute: minutes % 60, part: part), start: m.start, end: end);
  }
}
