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

/// One transaction (02): what it was (note, else category), category and time under it, signed amount.
/// + and − carry the meaning, not colour alone.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.record, this.onTap});

  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dayTime = DateFormat('dd/MM · HH:mm');

  final TransactionRecord record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool hasNote = record.note.isNotEmpty;
    final String when = DateUtils.isSameDay(record.occurredAt, DateTime.now()) ? _time.format(record.occurredAt) : _dayTime.format(record.occurredAt);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.h56),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
          child: Row(
            children: <Widget>[
              _RowIcon(iconKey: record.categoryIcon, tone: record.categoryTone, income: record.isIncome),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(hasNote ? record.note : record.categoryName, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        if (record.isFixedBill) ...<Widget>[
                          SizedBox(width: AppSpacing.w4),
                          Semantics(label: AppLocalizations.of(context).fixedBillsTitle, child: AppIcon(AppIcons.fixedBill, size: AppIconSize.small, color: palette.fixedBill)),
                        ],
                        if (record.isPending) ...<Widget>[SizedBox(width: AppSpacing.w4), AppIcon(AppIcons.pending, size: AppIconSize.small, color: palette.muted)],
                        if (record.hasBill) ...<Widget>[SizedBox(width: AppSpacing.w4), AppIcon(AppIcons.receipt, size: AppIconSize.small, color: palette.muted)],
                      ],
                    ),
                    SizedBox(height: AppSpacing.h2),
                    Text(hasNote ? '${record.categoryName} · $when' : when, style: AppTypography.caption(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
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

/// 40 round on the surface with a soft shadow; the icon takes the category's colour, money in stays green.
class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.iconKey, required this.tone, required this.income});

  final String iconKey;
  final int? tone;
  final bool income;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Container(
      width: AppSpacing.rowIcon,
      height: AppSpacing.rowIcon,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.surface,
        boxShadow: <BoxShadow>[BoxShadow(color: palette.shadow, blurRadius: AppSpacing.r4, offset: Offset(0, AppSpacing.h2 / 2))],
      ),
      child: Center(child: AppIcon(AppIcons.forCategory(iconKey), size: AppIconSize.small, color: income ? palette.income : palette.categoryColor(iconKey, tone: tone))),
    );
  }
}
