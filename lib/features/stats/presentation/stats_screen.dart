import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/presentation/widgets/month_header.dart';
import '../../transactions/providers.dart';
import '../../../core/widgets/app_controls.dart';
import '../domain/spending_breakdown.dart';
import '../domain/stats_math.dart';
import '../providers.dart';
import 'widgets/stats_bar_charts.dart';

/// Statistics (07): what the month cost and how it compares, a chart picker, then the chart with its legend in one card.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final SpendingBreakdown breakdown = ref.watch(spendingBreakdownProvider(monthKey)).value ?? const SpendingBreakdown(total: 0, slices: <CategorySpend>[]);
    final StatsChart chart = ref.watch(statsChartProvider);
    final List<MonthSpend> trend = ref.watch(trendProvider(monthKey));
    final bool empty = chart == StatsChart.trend ? trend.every((MonthSpend m) => m.amount == 0) : breakdown.slices.isEmpty;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, AppSpacing.navClearance(context)),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(l10n.navStats, style: AppTypography.title(palette))),
              const MonthHeader(compact: true),
            ],
          ),
          SizedBox(height: AppSpacing.h16),
          Text(l10n.statsSpent, style: AppTypography.overline(palette)),
          SizedBox(height: AppSpacing.h4),
          AmountText(amount: breakdown.total, style: AppTypography.display(palette).copyWith(color: palette.expense)),
          SizedBox(height: AppSpacing.h4),
          _Change(percent: ref.watch(monthChangeProvider(monthKey))),
          SizedBox(height: AppSpacing.h16),
          // Four equal tiles fill the row, so long labels shorten instead of overflowing.
          AppSegmented<StatsChart>(
            stacked: true,
            segments: <AppSegment<StatsChart>>[
              AppSegment<StatsChart>(StatsChart.donut, l10n.chartDonut, icon: AppIcons.chartDonut),
              AppSegment<StatsChart>(StatsChart.bars, l10n.chartBars, icon: AppIcons.chartBars),
              AppSegment<StatsChart>(StatsChart.daily, l10n.chartDaily, icon: AppIcons.stats),
              AppSegment<StatsChart>(StatsChart.trend, l10n.chartTrend, icon: AppIcons.chartTrend),
            ],
            selected: chart,
            onChanged: (StatsChart value) => ref.read(statsChartProvider.notifier).select(value),
          ),
          SizedBox(height: AppSpacing.h16),
          AppCard(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.w20),
              // With nothing recorded, every chart shows the same empty state; the picker stays so the tab never looks broken.
              child: empty
                  ? _EmptyStats(text: l10n.statsEmpty)
                  : Column(
                      children: <Widget>[
                        switch (chart) {
                          StatsChart.donut => _Donut(breakdown: breakdown),
                          StatsChart.bars => const SizedBox.shrink(),
                          StatsChart.daily => DailyChart(days: ref.watch(dailySpendProvider(monthKey))),
                          StatsChart.trend => TrendChart(months: trend),
                        },
                        if (chart != StatsChart.bars && breakdown.slices.isNotEmpty) SizedBox(height: AppSpacing.h16),
                        for (final (int index, CategorySpend slice) in breakdown.slices.indexed)
                          _LegendRow(slice: slice, color: palette.chart[index % palette.chart.length], showBar: chart == StatsChart.bars),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut({required this.breakdown});

  /// Hole and ring as parts of the donut's size, and the gap between slices.
  static const double holeRatio = 0.3;
  static const double ringRatio = 0.18;
  static const double sliceGap = 2;
  static const double startAtTop = -90;

  final SpendingBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CategorySpend top = breakdown.slices.first;
    final String summary = breakdown.slices.map((CategorySpend slice) => '${slice.name} ${(slice.share * 100).round()}%').join(', ');

    return Semantics(
      label: l10n.statsChartSummary(summary),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSpacing.donutSize,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            PieChart(
              PieChartData(
                sectionsSpace: sliceGap,
                centerSpaceRadius: AppSpacing.donutSize * holeRatio,
                startDegreeOffset: startAtTop,
                sections: <PieChartSectionData>[
                  for (final (int index, CategorySpend slice) in breakdown.slices.indexed)
                    PieChartSectionData(
                      value: slice.amount.toDouble(),
                      color: palette.chart[index % palette.chart.length],
                      radius: AppSpacing.donutSize * ringRatio,
                      showTitle: false,
                    ),
                ],
              ),
              duration: AppMotion.of(context, AppMotion.slow),
              curve: AppMotion.enter,
            ),
            // The biggest slice in the hole: its name, share and amount.
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(top.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption(palette)),
                Text(l10n.statsPercent((top.share * 100).round()), style: AppTypography.title(palette).copyWith(fontFeatures: AppTypography.tabular)),
                Text('${MoneyUtils.format(top.amount)} ${l10n.currencySuffix}', style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.slice, required this.color, required this.showBar});

  final CategorySpend slice;
  final Color color;

  /// The bars chart draws each share as a bar under its row.
  final bool showBar;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Semantics(
      label: '${slice.name} ${MoneyUtils.format(slice.amount)}${l10n.currencySuffix} ${l10n.statsPercent((slice.share * 100).round())}',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                // The swatch matches the slice; the name and amount carry the meaning on their own.
                DecoratedBox(
                  decoration: BoxDecoration(color: showBar ? palette.primary : color, shape: BoxShape.circle),
                  child: SizedBox.square(dimension: AppSpacing.w8),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(child: Text(slice.name, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (showBar) ...<Widget>[
                  Text(l10n.statsPercent((slice.share * 100).round()), style: AppTypography.caption(palette)),
                  SizedBox(width: AppSpacing.w8),
                ],
                Text(MoneyUtils.format(slice.amount), style: AppTypography.amount(palette)),
              ],
            ),
            if (showBar) ...<Widget>[
              SizedBox(height: AppSpacing.h8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.rPill),
                child: SizedBox(
                  height: AppSpacing.h8,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      ColoredBox(color: palette.track),
                      FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: slice.share, child: ColoredBox(color: palette.primary)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyStats extends StatelessWidget {
  const _EmptyStats({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.h32),
      child: Column(
        children: <Widget>[
          AppIcon(AppIcons.stats, size: AppIconSize.large, color: palette.faint),
          SizedBox(height: AppSpacing.h12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.body(palette).copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}

/// "12% more than last month"; the arrow says the direction, not only the colour.
class _Change extends StatelessWidget {
  const _Change({required this.percent});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? change = percent;

    if (change == null) return const SizedBox.shrink();
    final String text = change > 0 ? l10n.statsVsLastMonthUp(change) : (change < 0 ? l10n.statsVsLastMonthDown(-change) : l10n.statsVsLastMonthSame);
    final IconData icon = change > 0 ? AppIcons.up : (change < 0 ? AppIcons.down : AppIcons.flat);
    final Color color = change > 0 ? palette.danger : (change < 0 ? palette.income : palette.muted);

    return Row(
      children: <Widget>[
        AppIcon(icon, size: AppIconSize.small, color: color),
        SizedBox(width: AppSpacing.w4),
        Text(text, style: AppTypography.caption(palette).copyWith(color: color)),
      ],
    );
  }
}
