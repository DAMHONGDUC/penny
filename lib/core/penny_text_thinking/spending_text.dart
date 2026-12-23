import '../constants/vietnamese_text.dart';
import 'amount_reader.dart';
import 'clock_reader.dart';
import 'day_part.dart';
import 'day_reader.dart';
import 'printed_date.dart';
import 'spans.dart';
import 'spending_entry.dart';
import 'text_fold.dart';

/// The way in to everything the app reads out of text on the phone, with no network and no AI.
/// Works on the folded text, whose positions are the sentence's own.
abstract final class SpendingText {
  static final RegExp _separator = RegExp(r'[;\n+]|,(?!\d{3}(?!\d))|(?<![a-z0-9])' '${VietnameseText.noteAnd}' r'(?![a-z0-9])');
  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _edges = RegExp(r'^[\s,;:.+\-–—()]+|[\s,;:.+\-–—()]+$');

  /// The filter before any AI: whether [text] has a figure or a number word at all.
  static bool mayHoldAmount(String text) => AmountReader.mayHold(text);

  /// The first real day, with its hour, printed on a receipt or bill.
  static DateTime? printedDate(List<String> lines) => PrintedDate.find(lines);

  /// One entry for each amount in [text]; a single one with no amount when it has none. Empty only for blank text.
  static List<SpendingEntry> entries(String text, DateTime now) {
    if (text.trim().isEmpty) return const <SpendingEntry>[];
    final String folded = TextFold.fold(text);
    final bool plain = TextFold.isPlain(text);
    final List<Found<SaidDay>> ago = DayReader.ago(folded, text, now, plain: plain);
    final String dated = Spans.blank(folded, ago);
    final List<Found<SaidTime>> clocks = ClockReader.find(dated, text, plain: plain);
    final String timed = Spans.blank(dated, clocks);
    final List<Found<SaidDay>> named = DayReader.days(timed, text, now, plain: plain);
    final List<Found<SaidDay>> days = <Found<SaidDay>>[...ago, ...named];
    final String rest = Spans.blank(timed, named);
    final List<Found<int>> amounts = AmountReader.find(rest, text, plain: plain);
    final List<(int, int)> parts = _parts(rest, amounts);

    return <SpendingEntry>[
      for (final (int from, int to) in parts)
        _entry(
          text: text,
          from: from,
          to: to,
          amount: amounts.where((Found<int> a) => a.start >= from && a.end <= to).firstOrNull,
          day: days.where((Found<SaidDay> d) => d.start >= from && d.end <= to).firstOrNull ?? days.firstOrNull,
          clock: clocks.where((Found<SaidTime> c) => c.start >= from && c.end <= to).firstOrNull ?? clocks.firstOrNull,
          taken: <(int, int)>[
            for (final Found<int> a in amounts) (a.start, a.end),
            for (final Found<SaidDay> d in days) (d.start, d.end),
            for (final Found<SaidTime> c in clocks) (c.start, c.end),
          ],
          now: now,
        ),
    ];
  }

  /// One stretch of the sentence per amount: cut at commas and "and" first, then right after each amount.
  static List<(int, int)> _parts(String folded, List<Found<int>> amounts) {
    if (amounts.length < 2) return <(int, int)>[(0, folded.length)];
    final List<(int, int)> parts = <(int, int)>[];
    final List<int> cuts = <int>[
      for (final RegExpMatch m in _separator.allMatches(folded))
        if (!amounts.any((Found<int> a) => m.start >= a.start && m.start < a.end)) m.end,
      folded.length,
    ];
    int from = 0;

    for (final int cut in cuts) {
      final List<Found<int>> inside = amounts.where((Found<int> a) => a.start >= from && a.end <= cut).toList();

      // A clause with no amount belongs to the next one: "went to the market, fish 50k".
      if (inside.isEmpty) continue;
      // "45k coffee 30k bread": the amount comes first, so a stretch ends where the next amount starts.
      final bool leads = folded.substring(from, inside.first.start).replaceAll(_edges, '').isEmpty;

      for (final (int index, Found<int> amount) in inside.indexed) {
        final bool last = index == inside.length - 1;
        final int end = last ? cut : (leads ? inside[index + 1].start : amount.end);

        parts.add((from, end));
        from = end;
      }
    }
    // Words after the last amount stay with it.
    if (from < folded.length) parts.last = (parts.last.$1, folded.length);

    return parts;
  }

  static SpendingEntry _entry({
    required String text,
    required int from,
    required int to,
    required Found<int>? amount,
    required Found<SaidDay>? day,
    required Found<SaidTime>? clock,
    required List<(int, int)> taken,
    required DateTime now,
  }) {
    final StringBuffer kept = StringBuffer();

    for (int i = from; i < to; i++) {
      kept.write(taken.any(((int, int) t) => i >= t.$1 && i < t.$2) ? ' ' : text[i]);
    }
    final String said = kept.toString();
    final bool plus = amount != null && amount.start > 0 && text[amount.start - 1] == '+' && said.trim().startsWith('+');
    final DateTime at = _moment(day?.value, clock?.value, _partSaid(said, plain: TextFold.isPlain(text)), now);

    return SpendingEntry(title: _title(said), isIncome: plus || _isIncome(said), at: at.isAfter(now) ? now : at, amount: amount?.value);
  }

  /// The hour said, moved to the half of the day it was said for; with only a part of the day said, that part's usual hour.
  static DateTime _moment(SaidDay? day, SaidTime? clock, DayPart? meal, DateTime now) {
    if (day != null && day.exact && clock == null) return day.at;
    final DateTime date = day?.at ?? now;
    final DayPart? part = clock?.part ?? day?.part ?? (clock == null ? null : meal);
    final (int hour, int minute) = switch ((clock, part)) {
      (final SaidTime said, final DayPart part) => (part.hour24(said.hour), said.minute),
      (final SaidTime said, null) => (said.hour, said.minute),
      (null, final DayPart part) => (part.usual, 0),
      (null, null) => (now.hour, now.minute),
    };

    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  /// "An toi luc 8h": the part of the day left in the title.
  static DayPart? _partSaid(String said, {required bool plain}) => TextFold.words(said).map((String w) => DayPart.of(w, plain: plain)).nonNulls.firstOrNull;

  /// Whether an "in" word comes before any "out" word; out when there is none.
  static bool _isIncome(String said) {
    final List<String> words = TextFold.words(said);

    if (words.isEmpty) return false;
    if (words.first == VietnameseText.noteIncomeLead) return true;
    final int income = _firstOf(words, VietnameseText.incomeWords);
    final int expense = _firstOf(words, VietnameseText.expenseWords);

    return income >= 0 && (expense < 0 || income < expense);
  }

  static int _firstOf(List<String> words, List<String> phrases) {
    final List<int> found = <int>[
      for (final String phrase in phrases)
        if (TextFold.indexOf(words, TextFold.words(phrase)) case final int at when at >= 0) at,
    ]..sort();

    return found.firstOrNull ?? -1;
  }

  static String _title(String said) {
    List<String> words = said.replaceAll(_edges, '').split(_spaces).where((String w) => w.replaceAll(_edges, '').isNotEmpty).toList();

    if (words.length > 1 && <String>[VietnameseText.noteIncomeLead, VietnameseText.noteExpenseLead].contains(words.first.toLowerCase())) words = words.sublist(1);
    final List<String> trailing = TextFold.isPlain(said) ? VietnameseText.noteTrailingPlain : VietnameseText.noteTrailing;

    while (words.isNotEmpty && trailing.contains(words.last.toLowerCase())) {
      words.removeLast();
    }
    while (words.length > 1 && VietnameseText.noteLeading.contains(words.first.toLowerCase())) {
      words.removeAt(0);
    }
    final String title = words.join(' ').replaceAll(_edges, '');

    return title.isEmpty ? '' : title[0].toUpperCase() + title.substring(1);
  }
}
