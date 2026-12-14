import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../privacy/presentation/salary_masked.dart';
import '../../../privacy/providers.dart';
import '../../domain/entities/month_summary.dart';
import 'range_label.dart';

/// "Còn lại tháng này" card (02), naming the month when another is on show: what is left big, the used bar, then in and out on one line.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.summary, required this.monthKey});

  final MonthSummary summary;

  /// The month on show; only this month reads "tháng này".
  final String monthKey;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool negative = summary.remaining < 0;
    final String label = monthKey == MonthUtils.currentKey() ? l10n.homeRemaining : l10n.homeRemainingIn(RangeLabel.month(l10n, monthKey).toUpperCase());

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: AppTypography.overline(palette)),
            SizedBox(height: AppSpacing.h12),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: summary.remaining.toDouble()),
              duration: AppMotion.of(context, AppMotion.slow),
              curve: AppMotion.enter,
              builder: (BuildContext _, double value, Widget? _) => AmountText(
                amount: value.round(),
                negative: negative,
                style: AppTypography.display(palette).copyWith(color: negative ? palette.danger : palette.ink),
              ),
            ),
            SizedBox(height: AppSpacing.h20),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.rPill),
              child: SizedBox(
                height: AppSpacing.h4,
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
            SizedBox(height: AppSpacing.h12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Income is mostly salary, so it hides with it; what is left stays, it is what the day is planned by.
                SalaryMasked(
                  salary: summary.income > 0,
                  hidden: _Figure(label: l10n.homeIncome, value: '+${SalaryPrivacyController.dots}', color: palette.income),
                  child: _Figure(label: l10n.homeIncome, value: _signed(summary.income, isIncome: true), color: palette.income),
                ),
                _Figure(label: l10n.homeSpent, value: _signed(summary.spent, isIncome: false), color: palette.expense),
              ],
            ),
            if (summary.savings > 0 || summary.cardPayments > 0) ...<Widget>[
              SizedBox(height: AppSpacing.h4),
              // Savings and investing apart, and only what this month has; a long line wraps rather than clips.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.w16,
                runSpacing: AppSpacing.h4,
                children: <Widget>[
                  if (summary.saved > 0) _Figure(label: l10n.homeSaved, value: MoneyUtils.format(summary.saved), color: palette.muted),
                  if (summary.invested > 0) _Figure(label: l10n.homeInvested, value: MoneyUtils.format(summary.invested), color: palette.muted),
                  if (summary.cardPayments > 0) _Figure(label: l10n.homeCard, value: MoneyUtils.format(summary.cardPayments), color: palette.muted),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// No sign on zero: "−0" reads as a debt.
  String _signed(int amount, {required bool isIncome}) => amount == 0 ? MoneyUtils.format(0) : MoneyUtils.signed(amount, isIncome: isIncome);
}

/// "Thu +18.000.000": caption label, then the figure in its colour.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Text.rich(
      TextSpan(
        text: '$label ',
        style: AppTypography.caption(palette),
        children: <InlineSpan>[TextSpan(text: value, style: AppTypography.captionStrong(palette).copyWith(color: color, fontFeatures: AppTypography.tabular))],
      ),
    );
  }
}
