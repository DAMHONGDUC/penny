import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import '../../core/utils/month_utils.dart';
import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';
import 'domain/spending_breakdown.dart';
import 'domain/stats_math.dart';

final ProviderFamily<AsyncValue<SpendingBreakdown>, String> spendingBreakdownProvider = Provider.family<AsyncValue<SpendingBreakdown>, String>(
  (Ref ref, String monthKey) => ref.watch(monthTransactionsProvider(monthKey)).whenData((List<TransactionRecord> records) => SpendingBreakdown.of(records)),
);

/// Spending per day of the month.
final ProviderFamily<List<int>, String> dailySpendProvider = Provider.family<List<int>, String>(
  (Ref ref, String monthKey) => StatsMath.daily(monthKey, ref.watch(monthTransactionsProvider(monthKey)).value ?? const <TransactionRecord>[]),
);

/// Six months ending with [monthKey], oldest first.
final ProviderFamily<List<MonthSpend>, String> trendProvider = Provider.family<List<MonthSpend>, String>(
  (Ref ref, String monthKey) => <MonthSpend>[
    for (final String key in StatsMath.trendKeys(monthKey)) MonthSpend(monthKey: key, amount: ref.watch(spendingBreakdownProvider(key)).value?.total ?? 0),
  ],
);

/// Percent change against the month before; null without a base.
final ProviderFamily<int?, String> monthChangeProvider = Provider.family<int?, String>((Ref ref, String monthKey) {
  final int? current = ref.watch(spendingBreakdownProvider(monthKey)).value?.total;
  final int? previous = ref.watch(spendingBreakdownProvider(MonthUtils.previous(monthKey))).value?.total;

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
      AppLogger.info(LogFlow.stats, 'chart', <String, Object?>{'chart': chart.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.stats, 'chart not saved', error, stackTrace, <String, Object?>{'chart': chart.name});
    }
  }
}
