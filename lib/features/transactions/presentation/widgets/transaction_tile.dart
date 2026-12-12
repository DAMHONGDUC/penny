import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_record.dart';

/// One transaction (02): what it was (note, else category), then one muted line with the category,
/// the time and small marks (fixed bill, pending, photo). + and − carry the meaning, not colour alone.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.record, this.onTap});

  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dayTime = DateFormat('dd/MM · HH:mm');

  final TransactionRecord record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasNote = record.note.isNotEmpty;
    final String when = DateUtils.isSameDay(record.occurredAt, DateTime.now()) ? _time.format(record.occurredAt) : _dayTime.format(record.occurredAt);
    final String detail = hasNote ? '${record.categoryName} · $when' : when;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.h56),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
          child: Row(
            children: <Widget>[
              // A paid expense says so on its icon, so it reads apart from one still waiting for confirmation.
              _RowIcon(
                iconKey: record.categoryIcon,
                tone: record.categoryTone,
                income: record.isIncome,
                paidLabel: !record.isPending && !record.isIncome ? l10n.statusPaid : null,
              ),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(hasNote ? record.note : record.categoryName, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                    SizedBox(height: AppSpacing.h2),
                    // Marks sit on the quiet line, so every title starts and ends the same way.
                    Row(
                      children: <Widget>[
                        if (record.isFixedBill) _Mark(icon: AppIcons.fixedBill, label: l10n.fixedBillsTitle),
                        if (record.isPending) _Mark(icon: AppIcons.pending, label: l10n.pendingTitle),
                        if (record.hasBill) _Mark(icon: AppIcons.receipt, label: l10n.detailBill),
                        Flexible(child: Text(detail, style: AppTypography.caption(palette), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.w8),
              Text(
                MoneyUtils.signed(record.amount, isIncome: record.isIncome),
                style: AppTypography.amount(palette).copyWith(color: palette.amountColor(income: record.isIncome, fixedBill: record.isFixedBill)),
              ),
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

/// 40 round with a soft wash of the category's colour; money in stays green. A paid expense wears a verified badge on it.
class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.iconKey, required this.tone, required this.income, this.paidLabel});

  final String iconKey;
  final int? tone;
  final bool income;

  /// Set on a paid expense: the badge's label for screen readers.
  final String? paidLabel;

  /// How far the badge hangs past the circle's edge.
  static double get badgeOverhang => AppSpacing.w4;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color colour = income ? palette.income : palette.categoryColor(iconKey, tone: tone);

    final String? paid = paidLabel;
    final Widget circle = Container(
      width: AppSpacing.rowIcon,
      height: AppSpacing.rowIcon,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colour.withValues(alpha: AppPalette.washOpacity)),
      child: Center(child: AppIcon(AppIcons.forCategory(iconKey), size: AppIconSize.small, color: colour)),
    );

    if (paid == null) return circle;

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
              child: AppIcon(AppIcons.paid, size: AppIconSize.small, color: palette.primary, semanticLabel: paid),
            ),
          ),
        ),
      ],
    );
  }
}
