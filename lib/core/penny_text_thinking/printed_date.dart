/// The day and hour printed on a receipt or bill, day first as in Vietnam.
abstract final class PrintedDate {
  static final RegExp _date = RegExp(r'(?<!\d)(\d{1,2})[/.-](\d{1,2})[/.-](\d{4}|\d{2})(?!\d)');
  static final RegExp _time = RegExp(r'(?<!\d)(\d{1,2}):(\d{2})(?::(\d{2}))?');

  /// The first real date in [lines], with the time on its line or, failing that, the first time anywhere.
  static DateTime? find(List<String> lines) {
    for (final String line in lines) {
      for (final RegExpMatch date in _date.allMatches(line)) {
        final int year = int.parse(date[3]!);
        final DateTime day = DateTime(year < 100 ? 2000 + year : year, int.parse(date[2]!), int.parse(date[1]!));

        // DateTime rolls 31/02 over to March; that was no date.
        if (day.month != int.parse(date[2]!) || day.day != int.parse(date[1]!)) continue;
        final RegExpMatch? time = <String>[line, ...lines].map(_time.firstMatch).nonNulls.where((RegExpMatch m) => int.parse(m[1]!) < 24 && int.parse(m[2]!) < 60).firstOrNull;

        return time == null ? day : DateTime(day.year, day.month, day.day, int.parse(time[1]!), int.parse(time[2]!), int.parse(time[3] ?? '0'));
      }
    }

    return null;
  }
}
