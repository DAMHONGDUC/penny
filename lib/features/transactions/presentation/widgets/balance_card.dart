import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/month_summary.dart';

/// "Còn lại tháng này" card: what is left big, then in / out and the used bar.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool negative = summary.remaining < 0;

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.homeRemaining, style: AppTypography.overline(palette)),
            SizedBox(height: AppSpacing.h8),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: summary.remaining.toDouble()),
              duration: AppMotion.of(context, AppMotion.slow),
              curve: AppMotion.enter,
              builder: (BuildContext _, double value, Widget? _) => Text(
                '${negative ? '−' : ''}${MoneyUtils.format(value.round().abs())}${l10n.currencySuffix}',
                style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular, color: negative ? palette.danger : palette.ink),
              ),
            ),
            SizedBox(height: AppSpacing.h16),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.rPill),
              child: SizedBox(
                height: AppSpacing.h8,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Positioned.fill(child: ColoredBox(color: palette.track)),
                    AnimatedFractionallySizedBox(
                      duration: AppMotion.of(context, AppMotion.slow),
                      curve: AppMotion.enter,
                      alignment: Alignment.centerLeft,
                      // Over budget with no income left to measure against still reads as full.
                      widthFactor: negative ? 1 : summary.usedRatio,
                      heightFactor: 1,
                      child: ColoredBox(color: negative ? palette.danger : palette.primary),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.h16),
            Row(
              children: <Widget>[
                Expanded(child: _Figure(label: l10n.homeIncome, value: _signed(summary.income, isIncome: true), color: palette.income)),
                Expanded(child: _Figure(label: l10n.homeSpent, value: _signed(summary.spent, isIncome: false), color: palette.ink)),
              ],
            ),
            if (summary.savings > 0 || summary.cardPayments > 0) SizedBox(height: AppSpacing.h12),
            if (summary.savings > 0 || summary.cardPayments > 0)
              Row(
                children: <Widget>[
                  Expanded(child: _Figure(label: l10n.homeSaved, value: MoneyUtils.format(summary.savings), color: palette.muted)),
                  Expanded(child: _Figure(label: l10n.homeCard, value: MoneyUtils.format(summary.cardPayments), color: palette.muted)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// No sign on zero: "−0" reads as a debt.
  String _signed(int amount, {required bool isIncome}) => amount == 0 ? MoneyUtils.format(0) : MoneyUtils.signed(amount, isIncome: isIncome);
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTypography.caption(palette)),
        SizedBox(height: AppSpacing.h2),
        Text(value, style: AppTypography.amount(palette).copyWith(color: color)),
      ],
    );
  }
}
