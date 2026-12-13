import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_refresh.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_spans.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/presentation/widgets/date_filter_chip.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../../../core/widgets/app_controls.dart';
import '../domain/spending_breakdown.dart';
import '../domain/stats_math.dart';
import '../providers.dart';
import 'widgets/stats_bar_charts.dart';

/// Statistics (07): what the picked span cost and how it compares, a chart picker, then the chart with its legend in one card.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final (DateTime, DateTime)? picked = ref.watch(statsRangeProvider);
    final (DateTime, DateTime) span = ref.watch(statsSpanProvider);
    final SpendingBreakdown breakdown = ref.watch(spanBreakdownProvider(span)).value ?? const SpendingBreakdown(total: 0, slices: <CategorySpend>[]);
    final StatsChart chart = ref.watch(statsChartProvider);
    final List<MonthSpend> trend = ref.watch(trendProvider(MonthUtils.keyOf(span.$2)));
    final bool empty = chart == StatsChart.trend ? trend.every((MonthSpend m) => m.amount == 0) : breakdown.slices.isEmpty;
    final List<TransactionRecord> records = ref.watch(statsRecordsProvider);
    // A long span groups by month: a year of daily bars would be too thin to read.
    final bool byMonth = DateSpans.daysBetween(span.$1, span.$2) >= StatsMath.dailyLimit;

    return SafeArea(
      bottom: false,
      child: AppRefresh(
        screen: 'stats',
        providers: <ProviderOrFamily>[spanBreakdownProvider, trendProvider, statsRecordsProvider],
        child: ListView(
          physics: AppRefresh.physics,
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, AppSpacing.navClearance(context)),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(l10n.navStats, style: AppTypography.title(palette))),
                DateFilterChip(range: picked, monthKey: monthKey, onChanged: ref.read(statsRangeProvider.notifier).set),
              ],
            ),
            SizedBox(height: AppSpacing.h16),
            Text(l10n.statsSpent, style: AppTypography.overline(palette)),
            SizedBox(height: AppSpacing.h4),
            AmountText(amount: breakdown.total, style: AppTypography.display(palette).copyWith(color: palette.expense)),
            SizedBox(height: AppSpacing.h4),
            _Change(percent: ref.watch(statsChangeProvider), basis: _basis(span)),
            SizedBox(height: AppSpacing.h16),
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
            AppCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.w20),
                // With nothing recorded, every chart shows the same empty state; the picker stays so the tab never looks broken.
                child: empty
                    ? _EmptyStats(text: l10n.statsEmpty)
                    : _ChartSwitcher(
                        spanStart: span.$1,
                        child: KeyedSubtree(
                          key: ValueKey<(StatsChart, (DateTime, DateTime))>((chart, span)),
                          child: switch (chart) {
                            StatsChart.donut => _DonutCard(breakdown: breakdown),
                            StatsChart.bars => GrowIn(builder: (double grow) => _Legend(breakdown: breakdown, barGrow: grow)),
                            StatsChart.daily => _WithLegend(
                                breakdown: breakdown,
                                chart: GrowIn(
                                  builder: (double grow) => byMonth
                                      ? TrendChart(months: StatsMath.perMonth(span.$1, span.$2, records), grow: grow)
                                      : DailyChart(days: StatsMath.perDay(span.$1, span.$2, records), first: span.$1, grow: grow),
                                ),
                              ),
                            StatsChart.trend => _WithLegend(breakdown: breakdown, chart: GrowIn(builder: (double grow) => TrendChart(months: trend, grow: grow))),
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The month or year the span covers whole decides the wording; any other span compares with as many days before.
  static ChangeBasis _basis((DateTime, DateTime) span) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    if (DateSpans.yearOf(span.$1, span.$2, today) != null) return ChangeBasis.year;

    return DateSpans.monthOf(span.$1, span.$2, today) != null ? ChangeBasis.month : ChangeBasis.days;
  }

}

/// Swaps charts with a fade (§2.7 #12); a new span also slides in from the side it lies on (#15).
class _ChartSwitcher extends StatefulWidget {
  const _ChartSwitcher({required this.spanStart, required this.child});

  /// Slide distance, as a part of the card's width.
  static const double slide = 0.08;

  final DateTime spanStart;
  final Widget child;

  @override
  State<_ChartSwitcher> createState() => _ChartSwitcherState();
}

class _ChartSwitcherState extends State<_ChartSwitcher> {
  /// -1 an earlier span, 1 a later one, 0 the same span (a chart change only fades).
  int _direction = 0;

  @override
  void didUpdateWidget(_ChartSwitcher old) {
    super.didUpdateWidget(old);
    _direction = widget.spanStart == old.spanStart ? 0 : (widget.spanStart.isAfter(old.spanStart) ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final int direction = _direction;

    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.base),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(alignment: Alignment.topCenter, children: <Widget>[...previous, ?current]),
      transitionBuilder: (Widget child, Animation<double> animation) => FadeTransition(
        opacity: animation,
        child: direction == 0
            ? child
            : SlideTransition(
                position: Tween<Offset>(begin: Offset(_ChartSwitcher.slide * direction, 0), end: Offset.zero).animate(animation),
                child: child,
              ),
      ),
      child: widget.child,
    );
  }
}

/// A chart above the category legend.
class _WithLegend extends StatelessWidget {
  const _WithLegend({required this.breakdown, required this.chart});

  final SpendingBreakdown breakdown;
  final Widget chart;

  @override
  Widget build(BuildContext context) => Column(
        children: <Widget>[
          chart,
          if (breakdown.slices.isNotEmpty) SizedBox(height: AppSpacing.h16),
          _Legend(breakdown: breakdown),
        ],
      );
}

/// One row per category; [barGrow] draws each share as a growing bar (the bars chart), [selected] and [onTap] tie rows to the donut.
class _Legend extends StatelessWidget {
  const _Legend({required this.breakdown, this.barGrow, this.selected, this.onTap});

  final SpendingBreakdown breakdown;
  final double? barGrow;
  final int? selected;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final ValueChanged<int>? tap = onTap;

    return Column(
      children: <Widget>[
        for (final (int index, CategorySpend slice) in breakdown.slices.indexed)
          _LegendRow(
            slice: slice,
            color: palette.categoryColor(slice.iconKey, tone: slice.tone),
            barGrow: barGrow,
            selected: index == selected,
            onTap: tap == null ? null : () => tap(index),
          ),
      ],
    );
  }
}

/// The donut and its legend: tapping a row lifts its slice and names it in the hole (§2.7 #14).
class _DonutCard extends StatefulWidget {
  const _DonutCard({required this.breakdown});

  final SpendingBreakdown breakdown;

  @override
  State<_DonutCard> createState() => _DonutCardState();
}

class _DonutCardState extends State<_DonutCard> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final int? selected = _selected;

    return Column(
      children: <Widget>[
        GrowIn(builder: (double grow) => _Donut(breakdown: widget.breakdown, grow: grow, selected: selected)),
        SizedBox(height: AppSpacing.h16),
        _Legend(
          breakdown: widget.breakdown,
          selected: selected,
          onTap: (int index) {
            AppMotion.selection();
            setState(() => _selected = index == selected ? null : index);
          },
        ),
      ],
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut({required this.breakdown, required this.grow, required this.selected});

  /// Hole and ring as parts of the donut's size, and the gap between slices.
  static const double holeRatio = 0.3;
  static const double ringRatio = 0.18;
  static const double sliceGap = 2;
  static const double startAtTop = -90;

  final SpendingBreakdown breakdown;

  /// How much of the circle is drawn, from [GrowIn]: the rest is a clear slice that shrinks away, so the ring sweeps clockwise.
  final double grow;

  /// The slice picked in the legend, lifted outward and named in the hole; none names the biggest.
  final int? selected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int shown = selected ?? 0;
    final CategorySpend top = breakdown.slices[shown];
    final double ring = AppSpacing.donutSize * ringRatio;
    final double rest = grow >= 1 ? 0 : breakdown.total * (1 - grow) / (grow <= 0 ? 1 : grow);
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
                      color: palette.categoryColor(slice.iconKey, tone: slice.tone),
                      radius: index == selected ? ring + AppSpacing.w4 : ring,
                      showTitle: false,
                    ),
                  if (rest > 0) PieChartSectionData(value: rest, color: palette.surface.withValues(alpha: 0), radius: ring, showTitle: false),
                ],
              ),
              // The lift on a pick eases out; the sweep is driven by GrowIn.
              duration: grow >= 1 ? AppMotion.of(context, AppMotion.base) : Duration.zero,
              curve: AppMotion.enter,
            ),
            // The picked slice, else the biggest, in the hole; a new pick cross-fades.
            AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.base),
              child: Column(
                key: ValueKey<int>(shown),
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                Text(top.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption(palette)),
                Text(l10n.statsPercent((top.share * 100).round()), style: AppTypography.title(palette).copyWith(fontFeatures: AppTypography.tabular)),
                  Text('${MoneyUtils.format(top.amount)} ${l10n.currencySuffix}', style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.slice, required this.color, this.barGrow, this.selected = false, this.onTap});

  final CategorySpend slice;
  final Color color;

  /// The bars chart draws each share as a bar under its row, grown this far.
  final double? barGrow;

  /// Picked on the donut: the name turns primary.
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final bool showBar = barGrow != null;

    return Semantics(
      label: '${slice.name} ${MoneyUtils.format(slice.amount)}${l10n.currencySuffix} ${l10n.statsPercent((slice.share * 100).round())}',
      button: onTap != null,
      selected: selected,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                // The swatch matches the slice; the name and amount carry the meaning on their own.
                DecoratedBox(
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: SizedBox.square(dimension: AppSpacing.w8),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(
                    child: Text(
                      slice.name,
                      style: AppTypography.bodyStrong(palette).copyWith(color: selected ? palette.primary : palette.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
                      FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: slice.share * (barGrow ?? 1), child: ColoredBox(color: color)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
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
  const _Change({required this.percent, required this.basis});

  final int? percent;
  final ChangeBasis basis;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? change = percent;

    if (change == null) return const SizedBox.shrink();
    final String text = switch (basis) {
      ChangeBasis.month => change > 0 ? l10n.statsVsLastMonthUp(change) : (change < 0 ? l10n.statsVsLastMonthDown(-change) : l10n.statsVsLastMonthSame),
      ChangeBasis.year => change > 0 ? l10n.statsVsLastYearUp(change) : (change < 0 ? l10n.statsVsLastYearDown(-change) : l10n.statsVsLastYearSame),
      ChangeBasis.days => change > 0 ? l10n.statsVsBeforeUp(change) : (change < 0 ? l10n.statsVsBeforeDown(-change) : l10n.statsVsBeforeSame),
    };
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
