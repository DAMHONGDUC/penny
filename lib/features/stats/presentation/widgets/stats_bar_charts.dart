import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/stats_math.dart';

/// A chart's first show: [builder] gets 0 → 1 over [AppMotion.slow], so donuts sweep and bars grow; Reduce Motion starts at 1.
class GrowIn extends StatelessWidget {
  const GrowIn({super.key, required this.builder});

  final Widget Function(double grow) builder;

  @override
  Widget build(BuildContext context) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: AppMotion.of(context, AppMotion.slow),
          curve: AppMotion.enter,
          builder: (BuildContext _, double grow, Widget? _) {
            return builder(grow);
          },
        );
      }
}

/// Spending per day; the busiest day is named in the screen reader label.
class DailyChart extends StatelessWidget {
  const DailyChart({super.key, required this.days, required this.first, this.grow = 1});

  /// Every n-th day gets a label so they never collide.
  static const int labelEvery = 5;

  final List<int> days;

  /// The day the first bar stands for; each label is its bar's day of the month.
  final DateTime first;

  /// How far the bars have grown, from [GrowIn].
  final double grow;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int peak = days.fold(0, (int a, int b) => b > a ? b : a);
    final int peakDay = _dayAt(days.indexOf(peak));

    return Semantics(
      label: l10n.statsDailySummary(peakDay, '${MoneyUtils.format(peak)}${l10n.currencySuffix}'),
      excludeSemantics: true,
      child: _Bars(
        values: days,
        highlight: days.indexOf(peak),
        label: (int index) => (index + 1) % labelEvery == 0 || index == 0 ? '${_dayAt(index)}' : '',
        barWidth: AppSpacing.barWidth,
        grow: grow,
        palette: palette,
      ),
    );
  }

  int _dayAt(int index) => DateTime(first.year, first.month, first.day + index).day;
}

/// Six months of spending, the chosen month highlighted, with the average under it.
class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.months, this.grow = 1});

  final List<MonthSpend> months;

  /// How far the bars have grown, from [GrowIn].
  final double grow;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String summary = months.map((MonthSpend m) => '${l10n.homeMonth(MonthUtils.startOf(m.monthKey).month)} ${MoneyUtils.format(m.amount)}').join(', ');

    return Column(
      children: <Widget>[
        Semantics(
          label: l10n.statsTrendSummary(summary),
          excludeSemantics: true,
          child: _Bars(
            values: months.map((MonthSpend m) => m.amount).toList(),
            highlight: months.length - 1,
            label: (int index) => '${MonthUtils.startOf(months[index].monthKey).month}',
            barWidth: AppSpacing.w24,
            grow: grow,
            palette: palette,
          ),
        ),
        SizedBox(height: AppSpacing.h8),
        Text(l10n.statsAverage('${MoneyUtils.format(StatsMath.average(months))}${l10n.currencySuffix}'), style: AppTypography.caption(palette)),
      ],
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.highlight, required this.label, required this.barWidth, required this.grow, required this.palette});

  final List<int> values;
  final int highlight;
  final String Function(int index) label;
  final double barWidth;
  final double grow;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final AxisTitles none = const AxisTitles();

    return SizedBox(
      height: AppSpacing.barChartHeight,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: values.fold<int>(0, (int a, int b) => b > a ? b : a).toDouble(),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: const BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: none,
            rightTitles: none,
            topTitles: none,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: AppSpacing.h24,
                getTitlesWidget: (double value, TitleMeta _) {
                  return Padding(
                    padding: EdgeInsets.only(top: AppSpacing.h4),
                    child: Text(label(value.toInt()), style: AppTypography.caption(palette)),
                  );
                },
              ),
            ),
          ),
          barGroups: <BarChartGroupData>[
            for (final (int index, int value) in values.indexed)
              BarChartGroupData(
                x: index,
                barRods: <BarChartRodData>[
                  BarChartRodData(
                    toY: value * grow,
                    width: barWidth,
                    color: index == highlight ? palette.primary : palette.chart[2],
                    borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.r4)),
                  ),
                ],
              ),
          ],
        ),
        // GrowIn drives the growth; fl_chart's own tween would trail it frame by frame.
        duration: Duration.zero,
      ),
    );
  }
}
