import '../../../core/utils/date_spans.dart';
import '../../../core/utils/month_utils.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import 'spending_breakdown.dart';

/// The four ways Statistics can draw a month (PLAN.md §3).
enum StatsChart { donut, bars, daily, trend }

/// What the change line compares with: the month or year before, or as many days before.
enum ChangeBasis { month, year, days }

/// One month's spending, for the 6-month trend.
final class MonthSpend {
  const MonthSpend({required this.monthKey, required this.amount});

  final String monthKey;
  final int amount;
}

/// Numbers behind the charts; pure so they are tested without widgets.
final class StatsMath {
  static const int trendMonths = 6;

  /// Past this many days the by-day chart groups by month, so the bars stay readable.
  static const int dailyLimit = 62;

  /// Whole percent change against last month; null when last month had nothing to compare with.
  static int? changePercent({required int current, required int previous}) {
    if (previous <= 0) return null;

    return ((current - previous) * 100 / previous).round();
  }

  /// Spending per day from [start] to [end], both included; index 0 is [start].
  static List<int> perDay(DateTime start, DateTime end, List<TransactionRecord> records) {
    final List<int> totals = List<int>.filled(DateSpans.daysBetween(start, end) + 1, 0);

    for (final TransactionRecord record in records) {
      final int index = DateSpans.daysBetween(start, record.occurredAt);

      if (!SpendingBreakdown.isSpending(record) || index < 0 || index >= totals.length) continue;
      totals[index] += record.amount;
    }

    return totals;
  }

  /// Spending per month from [start]'s month to [end]'s, oldest first.
  static List<MonthSpend> perMonth(DateTime start, DateTime end, List<TransactionRecord> records) {
    final List<String> keys = <String>[MonthUtils.keyOf(start)];
    final Map<String, int> totals = <String, int>{};

    while (keys.last != MonthUtils.keyOf(end)) {
      keys.add(MonthUtils.next(keys.last));
    }
    for (final TransactionRecord record in records) {
      if (!SpendingBreakdown.isSpending(record)) continue;
      final String key = MonthUtils.keyOf(record.occurredAt);

      totals[key] = (totals[key] ?? 0) + record.amount;
    }

    return <MonthSpend>[for (final String key in keys) MonthSpend(monthKey: key, amount: totals[key] ?? 0)];
  }

  /// The [trendMonths] month keys ending with [monthKey], oldest first.
  static List<String> trendKeys(String monthKey) {
    final List<String> keys = <String>[monthKey];

    while (keys.length < trendMonths) {
      keys.insert(0, MonthUtils.previous(keys.first));
    }

    return keys;
  }

  /// Average of the months that had spending; empty months do not pull it down.
  static int average(List<MonthSpend> months) {
    final List<int> spent = months.map((MonthSpend m) => m.amount).where((int a) => a > 0).toList();

    return spent.isEmpty ? 0 : spent.reduce((int a, int b) => a + b) ~/ spent.length;
  }
}
