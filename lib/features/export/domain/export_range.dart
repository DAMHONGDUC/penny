/// The ranges the export screen offers (PLAN.md §3).
enum ExportRange { thisMonth, lastMonth, threeMonths, thisYear }

/// Start inclusive, end exclusive.
final class DateSpan {
  const DateSpan(this.start, this.end);

  final DateTime start;
  final DateTime end;
}

final class ExportRanges {
  static DateSpan of(ExportRange range, DateTime now) {
    final DateTime nextMonth = DateTime(now.year, now.month + 1);

    return switch (range) {
      ExportRange.thisMonth => DateSpan(DateTime(now.year, now.month), nextMonth),
      ExportRange.lastMonth => DateSpan(DateTime(now.year, now.month - 1), DateTime(now.year, now.month)),
      ExportRange.threeMonths => DateSpan(DateTime(now.year, now.month - 2), nextMonth),
      ExportRange.thisYear => DateSpan(DateTime(now.year), DateTime(now.year + 1)),
    };
  }
}
