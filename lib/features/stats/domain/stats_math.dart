import '../../../core/utils/month_utils.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import 'spending_breakdown.dart';

/// The four ways Statistics can draw a month (PLAN.md §3).
enum StatsChart { donut, bars, daily, trend }

/// One month's spending, for the 6-month trend.
final class MonthSpend {
  const MonthSpend({required this.monthKey, required this.amount});

  final String monthKey;
  final int amount;
}

/// Numbers behind the charts; pure so they are tested without widgets.
final class StatsMath {
  static const int trendMonths = 6;

  /// Whole percent change against last month; null when last month had nothing to compare with.
  static int? changePercent({required int current, required int previous}) {
    if (previous <= 0) return null;

    return ((current - previous) * 100 / previous).round();
  }

  /// Spending per day of [monthKey], index 0 is day 1; the month's length decides the list's.
  static List<int> daily(String monthKey, List<TransactionRecord> records) {
    final int days = MonthUtils.endOf(monthKey).subtract(const Duration(days: 1)).day;
    final List<int> totals = List<int>.filled(days, 0);

    for (final TransactionRecord record in records) {
      if (!SpendingBreakdown.isSpending(record) || MonthUtils.keyOf(record.occurredAt) != monthKey) continue;
      totals[record.occurredAt.day - 1] += record.amount;
    }

    return totals;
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
