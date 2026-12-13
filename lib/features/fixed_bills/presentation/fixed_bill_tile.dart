import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_notify_badge.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/presentation/category_badge.dart';
import '../domain/reminder_planner.dart';
import '../domain/saved_qr.dart';

/// One fixed bill: icon, name, its due date or "paid this period", and the amount when it is known.
class FixedBillTile extends StatelessWidget {
  const FixedBillTile({super.key, required this.bill, required this.onTap, this.trailing});

  static final DateFormat _dueFormat = DateFormat('dd/MM');

  final SavedQr bill;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    final bool paid = ReminderPlanner.paidThisPeriod(bill, now);
    final DateTime? due = ReminderPlanner.nextUnpaidDue(bill, now);
    final bool overdue = due != null && due.isBefore(DateTime(now.year, now.month, now.day));
    final int? amount = bill.amountMode == AmountMode.ask ? null : bill.amount;
    final String? status = paid ? l10n.fixedBillPaidThisPeriod : (due == null ? null : l10n.fixedBillDueIn(_dueFormat.format(due)));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        child: Row(
          children: <Widget>[
            // Only a bill with a due date has reminders to turn on or off.
            if (bill.hasDeadline) AppNotifyBadge(on: bill.remindOn, child: CategoryBadge(iconKey: bill.iconKey)) else CategoryBadge(iconKey: bill.iconKey),
            SizedBox(width: AppSpacing.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(bill.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette)),
                  if (status != null)
                    Row(
                      children: <Widget>[
                        if (paid) AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.income),
                        if (overdue && !paid) AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger),
                        if (paid || overdue) SizedBox(width: AppSpacing.w4),
                        Flexible(
                          child: Text(
                            status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(palette).copyWith(color: overdue && !paid ? palette.danger : null),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (amount != null) ...<Widget>[SizedBox(width: AppSpacing.w8), Text('${MoneyUtils.format(amount)}${l10n.currencySuffix}', style: AppTypography.amount(palette).copyWith(color: palette.fixedBill))],
            ?trailing,
          ],
        ),
      ),
    );
  }
}
