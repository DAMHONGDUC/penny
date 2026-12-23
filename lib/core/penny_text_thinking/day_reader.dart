import '../constants/vietnamese_text.dart';
import 'accents.dart';
import 'amount_reader.dart';
import 'day_part.dart';
import 'spans.dart';

/// A day as said, with its part ("toi qua"); [exact] when the hour is known too ("2 tieng truoc").
typedef SaidDay = ({DateTime at, DayPart? part, bool exact});

/// The day said in a sentence: "yesterday", a weekday, 20/12, "3 ngay truoc". Never a day after today. The forms follow Duckling and chrono.
abstract final class DayReader {
  /// A figure that goes on into an amount: "3 thang 2 trieu", "thu nam muoi nghin".
  static final String _notAmount = '(?!\\s*(?:${AmountReader.unit}|${Accents.pattern(<String>[...VietnameseText.noteTens, VietnameseText.noteDozen])})${Spans.end})';
  static final String _count = Accents.pattern(VietnameseText.noteCounts.keys);
  static final RegExp _date = RegExp(
    '${Spans.start}(?:(?:${VietnameseText.noteDay}|${VietnameseText.noteEarlyDay})\\s+)*(\\d{1,2})(?:[/-](\\d{1,2})|\\s+${VietnameseText.noteMonth}\\s+(\\d{1,2}|$_count))'
    '(?:(?:[/-]|\\s+${VietnameseText.noteYearsUnit}\\s+)(\\d{4}|\\d{2}))?(?![a-z0-9/])$_notAmount',
  );
  static final RegExp _dotted = RegExp('${Spans.start}(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})${Spans.end}');
  static final RegExp _dayOnly = RegExp(
    '${Spans.start}(?:${VietnameseText.noteDay}|${VietnameseText.noteEarlyDay})\\s+(\\d{1,2})${Spans.end}$_notAmount(?!\\s+(?:${VietnameseText.noteLunar})${Spans.end})',
  );
  static const String _units =
      '${VietnameseText.noteMinutesUnit}|${VietnameseText.noteHoursUnit}|${VietnameseText.noteDaysUnit}|${VietnameseText.noteWeeksUnit}|${VietnameseText.noteMonthsUnit}|${VietnameseText.noteYearsUnit}';
  static final String _amount = '\\d{1,3}|${Accents.pattern(<String>[VietnameseText.noteHalfOf])}|$_count';
  static final RegExp _ago = RegExp(
    '${Spans.start}(?:(?<since>(?:${VietnameseText.noteSince})\\s+)(?<n1>$_amount)\\s*(?<u1>$_units)(?:\\s+${VietnameseText.noteBefore})?|(?<!${VietnameseText.noteWeekdayPlain}\\s)(?<n2>$_amount)\\s*(?<u2>$_units)\\s+${VietnameseText.noteBefore})${Spans.end}',
  );
  static final RegExp _decimalTail = RegExp(r'^[.,]\d');
  static final RegExp _partBefore = RegExp('(?:^|(?<=\\s))(?:(${VietnameseText.noteMeals})\\s+)?(${DayPart.pattern})\\s+\$');
  static final RegExp _spaces = RegExp(r'\s+');

  /// "3 ngay truoc", "cach day 2 tieng", "nua tieng truoc", counted back from [now].
  static List<Found<SaidDay>> ago(String folded, String text, DateTime now, {required bool plain}) {
    final List<Found<SaidDay>> found = <Found<SaidDay>>[];

    for (final RegExpMatch m in _ago.allMatches(folded)) {
      final String said = m.namedGroup('n1') ?? m.namedGroup('n2')!;
      final String unit = m.namedGroup('u1') ?? m.namedGroup('u2')!;
      final int from = m.start + (m.namedGroup('since')?.length ?? 0);
      final String raw = text.substring(from, from + said.length);
      final bool half = Accents.same(raw, VietnameseText.noteHalfOf, plain: plain);
      final int? count = half ? 1 : int.tryParse(said) ?? Accents.of(VietnameseText.noteCounts, raw, plain: plain);
      final SaidDay? day = count == null ? null : _back(now, count, unit, half: half);

      if (day != null) found.add((value: day, start: m.start, end: m.end));
    }

    return found;
  }

  static SaidDay? _back(DateTime now, int count, String unit, {required bool half}) {
    bool among(String units) => units.split('|').contains(unit);
    SaidDay days(int days) => (at: DateTime(now.year, now.month, now.day - days), part: null, exact: false);
    SaidDay months(int months) {
      final int last = DateTime(now.year, now.month - months + 1, 0).day;

      return (at: DateTime(now.year, now.month - months, now.day > last ? last : now.day), part: null, exact: false);
    }

    if (among(VietnameseText.noteHoursUnit)) return (at: now.subtract(Duration(minutes: half ? 30 : count * 60)), part: null, exact: true);
    if (among(VietnameseText.noteMonthsUnit)) return half ? days(15) : months(count);
    if (half) return null;
    if (among(VietnameseText.noteMinutesUnit)) return (at: now.subtract(Duration(minutes: count)), part: null, exact: true);
    if (among(VietnameseText.noteDaysUnit)) return days(count);

    return among(VietnameseText.noteWeeksUnit) ? days(count * DateTime.daysPerWeek) : months(count * DateTime.monthsPerYear);
  }

  /// Every day in [folded]; [text] is the same with its accents, which tell a weekday from money in.
  static List<Found<SaidDay>> days(String folded, String text, DateTime now, {required bool plain}) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<Found<SaidDay>> found = <Found<SaidDay>>[];

    for (final MapEntry<String, int> entry in VietnameseText.noteDaysAgo.entries) {
      for (final RegExpMatch m in RegExp('${Spans.start}(?:${entry.key})${Spans.end}').allMatches(folded)) {
        final DayPart? part = text.substring(m.start, m.end).split(_spaces).map((String w) => DayPart.of(w, plain: plain)).nonNulls.firstOrNull;

        // "toi qua nha ban" is "I went over", not last night.
        if (part == null && RegExp('^(?:${DayPart.pattern})\\s').hasMatch(m[0]!)) continue;
        found.add((value: (at: DateTime(today.year, today.month, today.day - entry.value), part: part, exact: false), start: m.start, end: m.end));
      }
    }
    for (final MapEntry<int, String> entry in VietnameseText.noteWeekdays.entries) {
      final RegExp pattern = RegExp(
        '${Spans.start}(?<!${VietnameseText.noteTerminal}\\s)(?:${entry.value})${Spans.end}$_notAmount(?:\\s+(?:(${VietnameseText.noteLastWeek})|(${VietnameseText.noteJustGone})|${VietnameseText.noteThisWeek})${Spans.end})?',
      );

      for (final RegExpMatch m in pattern.allMatches(folded)) {
        // "thu 45.000" is money in, not a weekday; so is "thu 5,5tr".
        if (_decimalTail.hasMatch(folded.substring(m.end))) continue;
        if (!plain && text.substring(m.start, m.end).toLowerCase().startsWith('${VietnameseText.noteWeekdayPlain} ')) continue;
        final int back = (now.weekday - entry.key) % DateTime.daysPerWeek;
        // "Last week" is the calendar week before this one, whatever today is.
        final int days = switch ((m[1], m[2])) {
          (final String _, _) => now.weekday - entry.key + DateTime.daysPerWeek,
          (_, final String _) when back == 0 => DateTime.daysPerWeek,
          _ => back,
        };
        final (DayPart? part, int start) = _before(folded, text, m.start, plain: plain);

        found.add((value: (at: DateTime(today.year, today.month, today.day - days), part: part, exact: false), start: start, end: m.end));
      }
    }
    for (final RegExpMatch m in _date.allMatches(folded)) {
      final String said = m[2] ?? m[3]!;
      final int wordAt = folded.indexOf(said, m.start + m[0]!.indexOf(m[1]!) + m[1]!.length);
      final int? month = int.tryParse(said) ?? Accents.of(VietnameseText.noteCounts, text.substring(wordAt, wordAt + said.length), plain: plain);

      _add(found, m, month == null ? null : _calendar(today, int.parse(m[1]!), month, m[4]));
    }
    for (final RegExpMatch m in _dotted.allMatches(folded)) {
      _add(found, m, _calendar(today, int.parse(m[1]!), int.parse(m[2]!), m[3]));
    }
    for (final RegExpMatch m in _dayOnly.allMatches(Spans.blank(folded, found))) {
      final int day = int.parse(m[1]!);
      final DateTime month = DateTime(today.year, day > today.day ? today.month - 1 : today.month);

      _add(found, m, _calendar(today, day, month.month, '${month.year}'));
    }

    return found..sort((Found<SaidDay> a, Found<SaidDay> b) => a.start.compareTo(b.start));
  }

  static void _add(List<Found<SaidDay>> found, RegExpMatch m, DateTime? day) {
    if (day != null) found.add((value: (at: day, part: null, exact: false), start: m.start, end: m.end));
  }

  /// "toi thu 6": the part said right before a day and where the day's words then start; a meal ("an toi") keeps its word.
  static (DayPart?, int) _before(String folded, String text, int start, {required bool plain}) {
    final RegExpMatch? m = _partBefore.firstMatch(folded.substring(0, start));

    if (m == null) return (null, start);
    final int at = start - (m[0]!.length - m[0]!.lastIndexOf(m[2]!));
    final DayPart? part = DayPart.of(text.substring(at, at + m[2]!.length), plain: plain);

    return (part, part == null || m[1] != null ? start : at);
  }

  /// A real day not after today; with no year said, the latest one that is.
  static DateTime? _calendar(DateTime today, int day, int month, String? year) {
    final int said = switch (year) {
      null => today.year,
      final String y when y.length == 2 => 2000 + int.parse(y),
      final String y => int.parse(y),
    };
    DateTime date = DateTime(said, month, day);

    if (year == null && date.isAfter(today)) date = DateTime(said - 1, month, day);

    return month < 1 || month > 12 || date.day != day || date.month != month || date.isAfter(today) ? null : date;
  }
}
