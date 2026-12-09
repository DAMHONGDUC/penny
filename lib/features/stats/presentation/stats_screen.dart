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
import '../domain/spending_breakdown.dart';
import '../providers.dart';

/// Statistics: the month's spending as a donut, with the legend as a list of shares.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final SpendingBreakdown breakdown = ref.watch(spendingBreakdownProvider(monthKey)).value ?? const SpendingBreakdown(total: 0, slices: <CategorySpend>[]);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h16, AppSpacing.gutter, AppSpacing.h24),
        children: <Widget>[
          const MonthHeader(),
          SizedBox(height: AppSpacing.h16),
          if (breakdown.slices.isEmpty) _EmptyStats(text: l10n.statsEmpty),
          if (breakdown.slices.isNotEmpty) _Donut(breakdown: breakdown),
          if (breakdown.slices.isNotEmpty) SizedBox(height: AppSpacing.sectionGap),
          if (breakdown.slices.isNotEmpty)
            AppCard(
              child: Column(
                children: <Widget>[
                  for (final (int index, CategorySpend slice) in breakdown.slices.indexed) ...<Widget>[
                    if (index > 0) const AppDivider(),
                    _LegendRow(slice: slice, color: palette.chart[index % palette.chart.length]),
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
  const _LegendRow({required this.slice, required this.color});

  final CategorySpend slice;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
      child: Row(
        children: <Widget>[
          // The swatch matches the slice; the name and percentage carry the meaning on their own.
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: SizedBox.square(dimension: AppSpacing.w8),
          ),
          SizedBox(width: AppSpacing.w12),
          CategoryBadge(iconKey: slice.iconKey),
          SizedBox(width: AppSpacing.w12),
          Expanded(child: Text(slice.name, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(MoneyUtils.format(slice.amount), style: AppTypography.amount(palette)),
              Text(l10n.statsPercent((slice.share * 100).round()), style: AppTypography.caption(palette)),
            ],
          ),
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
          Text(text, textAlign: TextAlign.center, style: AppTypography.body(palette).copyWith(color: palette.muted)),
        ],
      ),
    );
  }
}
