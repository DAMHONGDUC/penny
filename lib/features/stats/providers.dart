import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import '../../core/utils/date_spans.dart';
import '../../core/utils/month_utils.dart';
import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';
import 'domain/spending_breakdown.dart';
import 'domain/stats_math.dart';

final ProviderFamily<AsyncValue<SpendingBreakdown>, String> spendingBreakdownProvider = Provider.family<AsyncValue<SpendingBreakdown>, String>(
  (Ref ref, String monthKey) => ref.watch(monthTransactionsProvider(monthKey)).whenData((List<TransactionRecord> records) => SpendingBreakdown.of(records)),
);

/// Six months ending with [monthKey], oldest first.
final ProviderFamily<List<MonthSpend>, String> trendProvider = Provider.family<List<MonthSpend>, String>(
  (Ref ref, String monthKey) => <MonthSpend>[
    for (final String key in StatsMath.trendKeys(monthKey)) MonthSpend(monthKey: key, amount: ref.watch(spendingBreakdownProvider(key)).value?.total ?? 0),
  ],
);

final NotifierProvider<StatsRangeController, (DateTime, DateTime)?> statsRangeProvider =
    NotifierProvider<StatsRangeController, (DateTime, DateTime)?>(StatsRangeController.new);

/// The span picked on Statistics, first and last day; null shows the month on show, and another month drops it.
final class StatsRangeController extends Notifier<(DateTime, DateTime)?> {
  @override
  (DateTime, DateTime)? build() {
    ref.listen<String>(selectedMonthProvider, (String? _, String _) => state = null);

    return null;
  }

  void set((DateTime, DateTime)? range) {
    AppLogger.info(LogFlow.stats, 'range/choose', 'statistics date range chosen', <String, Object?>{'start': range?.$1.toIso8601String(), 'end': range?.$2.toIso8601String()});
    state = range;
  }
}

/// First and last day Statistics covers: the picked span, else the month on show up to today.
final Provider<(DateTime, DateTime)> statsSpanProvider = Provider<(DateTime, DateTime)>((Ref ref) {
  final DateTime start = MonthUtils.startOf(ref.watch(selectedMonthProvider));
  final DateTime now = DateTime.now();

  return ref.watch(statsRangeProvider) ?? DateSpans.month(start.year, start.month, DateTime(now.year, now.month, now.day));
});

/// Spending of a span, first and last day included.
final ProviderFamily<AsyncValue<SpendingBreakdown>, (DateTime, DateTime)> spanBreakdownProvider =
    Provider.family<AsyncValue<SpendingBreakdown>, (DateTime, DateTime)>((Ref ref, (DateTime, DateTime) span) {
      final DateTime end = span.$2;

      return ref.watch(rangeTransactionsProvider((span.$1, DateTime(end.year, end.month, end.day + 1)))).whenData(SpendingBreakdown.of);
    });

/// The by-day chart's records for the span on show.
final Provider<List<TransactionRecord>> statsRecordsProvider = Provider<List<TransactionRecord>>((Ref ref) {
  final (DateTime, DateTime) span = ref.watch(statsSpanProvider);
  final DateTime end = span.$2;

  return ref.watch(rangeTransactionsProvider((span.$1, DateTime(end.year, end.month, end.day + 1)))).value ?? const <TransactionRecord>[];
});

/// Percent change against the month, year or days before the span on show; null without a base.
final Provider<int?> statsChangeProvider = Provider<int?>((Ref ref) {
  final (DateTime, DateTime) span = ref.watch(statsSpanProvider);
  final DateTime now = DateTime.now();
  final int? current = ref.watch(spanBreakdownProvider(span)).value?.total;
  final int? previous = ref.watch(spanBreakdownProvider(DateSpans.before(span.$1, span.$2, DateTime(now.year, now.month, now.day)))).value?.total;

  return current == null || previous == null ? null : StatsMath.changePercent(current: current, previous: previous);
});

/// The chart picked last, kept per device.
final NotifierProvider<StatsChartController, StatsChart> statsChartProvider = NotifierProvider<StatsChartController, StatsChart>(StatsChartController.new);

final class StatsChartController extends Notifier<StatsChart> {
  @override
  StatsChart build() => StatsChart.values.asNameMap()[ref.read(preferencesProvider).getString(PreferenceKeys.statsChart)] ?? StatsChart.donut;

  Future<void> select(StatsChart chart) async {
    state = chart;
    try {
      await ref.read(preferencesProvider).setString(PreferenceKeys.statsChart, chart.name);
      AppLogger.info(LogFlow.stats, 'chart/choose', 'statistics chart chosen', <String, Object?>{'chart': chart.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.stats, 'chart/choose', 'could not save the chosen chart', error, stackTrace, <String, Object?>{'chart': chart.name});
    }
  }
}
