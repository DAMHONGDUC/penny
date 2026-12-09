import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../categories/presentation/category_badge.dart';
import '../../domain/entities/transaction_record.dart';

/// One transaction: category, note or time, signed amount (+ and − carry the meaning, not colour alone).
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.record, this.onTap});

  static final DateFormat _when = DateFormat('dd/MM · HH:mm');

  final TransactionRecord record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final String detail = record.note.isEmpty ? _when.format(record.occurredAt) : '${record.note} · ${_when.format(record.occurredAt)}';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        child: Row(
          children: <Widget>[
            CategoryBadge(iconKey: record.categoryIcon),
            SizedBox(width: AppSpacing.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(record.categoryName, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      if (record.isPending) ...<Widget>[
                        SizedBox(width: AppSpacing.w4),
                        AppIcon(AppIcons.pending, size: AppIconSize.small, color: palette.muted),
                      ],
                      if (record.hasBill) ...<Widget>[SizedBox(width: AppSpacing.w4), AppIcon(AppIcons.receipt, size: AppIconSize.small, color: palette.muted)],
                    ],
                  ),
                  SizedBox(height: AppSpacing.h2),
                  Text(detail, style: AppTypography.caption(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.w8),
            Text(
              MoneyUtils.signed(record.amount, isIncome: record.isIncome),
              style: AppTypography.amount(palette).copyWith(color: record.isIncome ? palette.income : palette.ink),
            ),
          ],
        ),
      ),
    );
  }
}
