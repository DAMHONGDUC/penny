import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formats.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../../privacy/presentation/salary_masked.dart';
import '../../../privacy/providers.dart';
import '../../domain/entities/transaction_record.dart';

/// One transaction (02): its title, a muted line with its source's mark and category, then the time with the photo mark.
/// The amount ends the row, a lock after it when it is a fixed bill; + and − carry the meaning, not colour alone.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.record, this.onTap});

  final TransactionRecord record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    // Today says so before the time; any other day gives its date.
    final String when = DateUtils.isSameDay(record.occurredAt, DateTime.now())
        ? l10n.transactionTodayAt(AppDateFormats.time.format(record.occurredAt))
        : AppDateFormats.dayTime.format(record.occurredAt);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.h56),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
          child: Row(
            children: <Widget>[
              // An expense says on its icon whether it is paid (verified) or still waiting for confirmation.
              _RowIcon(
                iconKey: record.categoryIcon,
                tone: record.categoryTone,
                income: record.isIncome,
                badge: record.isPending
                    ? (icon: AppIcons.pending, colour: palette.muted, label: l10n.pendingTitle)
                    : record.isIncome
                        ? null
                        : (icon: AppIcons.paid, colour: palette.income, label: l10n.statusPaid),
              ),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(record.displayTitle, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                    SizedBox(height: AppSpacing.h2),
                    // Where the money came from, then the category.
                    Row(
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(right: AppSpacing.w4),
                          child: WalletMark(walletId: record.walletId, size: AppSpacing.walletMarkSmall),
                        ),
                        Flexible(child: Text(record.categoryName, style: AppTypography.caption(palette), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                    SizedBox(height: AppSpacing.h2),
                    // The time on a line of its own, with the bill photo mark before it, so every title starts the same way.
                    Row(
                      children: <Widget>[
                        if (record.hasBill) _Mark(icon: AppIcons.receipt, label: l10n.detailBill),
                        Flexible(
                          child: Text(when, style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.w8),
              SalaryMasked(
                salary: SalaryPrivacyController.isSalary(record),
                hidden: Text('+${SalaryPrivacyController.dots}', style: AppTypography.amount(palette).copyWith(color: palette.income)),
                child: Text(
                  MoneyUtils.signed(record.amount, isIncome: record.isIncome),
                  style: AppTypography.amount(palette).copyWith(color: palette.amountColor(income: record.isIncome, fixedBill: record.isFixedBill)),
                ),
              ),
              // A fixed bill's lock right after its amount.
              if (record.isFixedBill) ...<Widget>[
                SizedBox(width: AppSpacing.w4),
                Semantics(label: l10n.fixedBillsTitle, child: AppIcon(AppIcons.lock, size: AppIconSize.small, color: palette.muted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A small muted mark before the quiet line; screen readers get its [label].
class _Mark extends StatelessWidget {
  const _Mark({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: AppSpacing.w4),
      child: Semantics(label: label, child: AppIcon(icon, size: AppIconSize.small, color: context.palette.muted)),
    );
  }
}

/// The status badge on a row icon: what it shows, in which colour, and what screen readers say.
typedef _Badge = ({IconData icon, Color colour, String label});

/// A 40 round neutral fill; only the icon takes the category's colour, and money in stays green.
/// A corner badge gives the status: verified when paid, a clock while waiting for confirmation.
class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.iconKey, required this.tone, required this.income, this.badge});

  final String iconKey;
  final int? tone;
  final bool income;

  /// Null on money in: it has no status to show.
  final _Badge? badge;

  /// How far the badge hangs past the circle's edge.
  static double get badgeOverhang => AppSpacing.w4;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color colour = income ? palette.income : palette.categoryColor(iconKey, tone: tone);

    final _Badge? mark = badge;
    final Widget circle = Container(
      width: AppSpacing.rowIcon,
      height: AppSpacing.rowIcon,
      decoration: BoxDecoration(shape: BoxShape.circle, color: palette.chip),
      child: Center(child: AppIcon(AppIcons.forCategory(iconKey), size: AppIconSize.small, color: colour)),
    );

    if (mark == null) return circle;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        circle,
        Positioned(
          right: -badgeOverhang,
          bottom: -badgeOverhang,
          // A ring of the page colour cuts the badge out of the circle under it.
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: palette.background),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.h2 / 2),
              child: AppIcon(mark.icon, size: AppIconSize.small, color: mark.colour, semanticLabel: mark.label),
            ),
          ),
        ),
      ],
    );
  }
}
