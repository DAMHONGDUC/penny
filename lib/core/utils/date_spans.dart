/// Whole months and years as day ranges, cut at [today] so nothing reaches the future.
abstract final class DateSpans {
  static (DateTime, DateTime) month(int year, int month, DateTime today) => _cut(DateTime(year, month), DateTime(year, month + 1, 0), today);

  static (DateTime, DateTime) year(int year, DateTime today) => _cut(DateTime(year), DateTime(year, DateTime.december, 31), today);

  /// The month [start]–[end] covers exactly, or null.
  static DateTime? monthOf(DateTime start, DateTime end, DateTime today) =>
      start.day == 1 && month(start.year, start.month, today) == (start, end) ? start : null;

  /// The year [start]–[end] covers exactly, or null.
  static int? yearOf(DateTime start, DateTime end, DateTime today) =>
      start.month == DateTime.january && start.day == 1 && year(start.year, today) == (start, end) ? start.year : null;

  /// What [start]–[end] is compared with: the month or year before, else as many days just before it.
  static (DateTime, DateTime) before(DateTime start, DateTime end, DateTime today) {
    final int? wholeYear = yearOf(start, end, today);
    final DateTime? wholeMonth = monthOf(start, end, today);

    if (wholeYear != null) return (DateTime(wholeYear - 1), DateTime(wholeYear - 1, DateTime.december, 31));
    if (wholeMonth != null) return (DateTime(wholeMonth.year, wholeMonth.month - 1), DateTime(wholeMonth.year, wholeMonth.month, 0));
    final int days = daysBetween(start, end) + 1;

    return (DateTime(start.year, start.month, start.day - days), DateTime(start.year, start.month, start.day - 1));
  }

  /// Calendar days from [from] to [to], whatever the clock time or a daylight-saving shift.
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  static (DateTime, DateTime) _cut(DateTime start, DateTime end, DateTime today) => (start, end.isAfter(today) ? today : end);
}
