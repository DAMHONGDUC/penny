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
import '../../categories/presentation/category_badge.dart';
import '../../transactions/presentation/widgets/month_header.dart';
import '../../transactions/providers.dart';
import '../../../core/widgets/app_controls.dart';
import '../domain/spending_breakdown.dart';
import '../domain/stats_math.dart';
import '../providers.dart';
import 'widgets/stats_bar_charts.dart';

/// Statistics: the month's spending as a donut, with the legend as a list of shares.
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
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h16, AppSpacing.gutter, AppSpacing.h24),
        children: <Widget>[
          const MonthHeader(),
          SizedBox(height: AppSpacing.h12),
          // Four equal segments fill the row, so long labels shorten instead of overflowing.
          AppSegmented<StatsChart>(
            segments: <AppSegment<StatsChart>>[
              AppSegment<StatsChart>(StatsChart.donut, l10n.chartDonut),
              AppSegment<StatsChart>(StatsChart.bars, l10n.chartBars),
              AppSegment<StatsChart>(StatsChart.daily, l10n.chartDaily),
              AppSegment<StatsChart>(StatsChart.trend, l10n.chartTrend),
            ],
            selected: chart,
            onChanged: (StatsChart value) => ref.read(statsChartProvider.notifier).select(value),
          ),
          SizedBox(height: AppSpacing.h16),
          // With nothing recorded, every chart shows the same empty state; the picker stays so the tab never looks broken.
          if (empty) _EmptyStats(text: l10n.statsEmpty),
          if (!empty)
            Center(
              child: switch (chart) {
                StatsChart.donut => _Donut(breakdown: breakdown),
                StatsChart.bars => _Total(amount: breakdown.total),
                StatsChart.daily => DailyChart(days: ref.watch(dailySpendProvider(monthKey))),
                StatsChart.trend => TrendChart(months: trend),
              },
            ),
          if (breakdown.slices.isNotEmpty) ...<Widget>[SizedBox(height: AppSpacing.h12), _Change(percent: ref.watch(monthChangeProvider(monthKey)))],
          if (breakdown.slices.isNotEmpty) SizedBox(height: AppSpacing.sectionGap),
          if (breakdown.slices.isNotEmpty)
            AppCard(
              child: Column(
                children: <Widget>[
                  for (final (int index, CategorySpend slice) in breakdown.slices.indexed) ...<Widget>[
                    if (index > 0) const AppDivider(),
                    _LegendRow(slice: slice, color: palette.chart[index % palette.chart.length], showBar: chart == StatsChart.bars),
                  ],
                ],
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
  static const double holeRatio = 0.36;
  static const double ringRatio = 0.12;
  static const double sliceGap = 2;
  static const double startAtTop = -90;

  final SpendingBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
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
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(l10n.statsSpent, style: AppTypography.overline(palette)),
                SizedBox(height: AppSpacing.h4),
                Text('${MoneyUtils.format(breakdown.total)}${l10n.currencySuffix}', style: AppTypography.amount(palette)),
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

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              // The swatch matches the slice; the name and percentage carry the meaning on their own.
              DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: SizedBox.square(dimension: AppSpacing.w8),
              ),
              SizedBox(width: AppSpacing.w12),
              CategoryBadge(iconKey: slice.iconKey),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Text(slice.name, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(MoneyUtils.format(slice.amount), style: AppTypography.amount(palette)),
                  Text(l10n.statsPercent((slice.share * 100).round()), style: AppTypography.caption(palette)),
                ],
              ),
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
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: slice.share,
                      child: ColoredBox(color: palette.primary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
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
      padding: EdgeInsets.symmetric(vertical: AppSpacing.h48),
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

class _Total extends StatelessWidget {
  const _Total({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      children: <Widget>[
        Text(l10n.statsSpent, style: AppTypography.overline(palette)),
        SizedBox(height: AppSpacing.h4),
        Text('${MoneyUtils.format(amount)}${l10n.currencySuffix}', style: AppTypography.title(palette).copyWith(fontFeatures: AppTypography.tabular)),
      ],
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
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        AppIcon(icon, size: AppIconSize.small, color: color),
        SizedBox(width: AppSpacing.w4),
        Text(text, style: AppTypography.captionStrong(palette).copyWith(color: color)),
      ],
    );
  }
}
