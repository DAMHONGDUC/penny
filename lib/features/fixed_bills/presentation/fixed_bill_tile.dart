import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_notify_badge.dart';
import '../../../core/widgets/app_status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/presentation/category_badge.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../domain/reminder_planner.dart';
import '../domain/saved_qr.dart';

/// One recurring item: icon and name; its source's mark with the due date beside it; a status pill on its own line, always;
/// the amount at the end when it is known.
class FixedBillTile extends ConsumerWidget {
  const FixedBillTile({super.key, required this.bill, required this.onTap});

  static final DateFormat _dueFormat = DateFormat('dd/MM');

  /// "Paid this period", "Due 05/01" or "Overdue since 05/01", in the bill's own words; null when it has no deadline.
  static String? status(AppLocalizations l10n, SavedQr bill, DateTime now) {
    final DateTime? due = ReminderPlanner.nextUnpaidDue(bill, now);

    if (ReminderPlanner.paidThisPeriod(bill, now)) return bill.isIncome ? l10n.fixedIncomeReceivedThisPeriod : l10n.fixedBillPaidThisPeriod;
    if (due == null) return null;

    return due.isBefore(DateTime(now.year, now.month, now.day)) ? l10n.fixedOverdue(_dueFormat.format(due)) : l10n.fixedBillDueIn(_dueFormat.format(due));
  }

  final SavedQr bill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    final bool paid = ReminderPlanner.paidThisPeriod(bill, now);
    final DateTime? due = ReminderPlanner.nextUnpaidDue(bill, now);
    final bool overdue = due != null && due.isBefore(DateTime(now.year, now.month, now.day));
    final int? amount = bill.amountMode == AmountMode.ask ? null : bill.amount;
    final bool hasWallet = (ref.watch(walletsProvider).value ?? const <Wallet>[]).any((Wallet w) => w.id == bill.walletId);
    // Every row has a status: paid / received, overdue, or not yet.
    final (String statusText, AppStatusKind statusKind) = paid
        ? (bill.isIncome ? l10n.fixedIncomeReceivedThisPeriod : l10n.fixedBillPaidThisPeriod, AppStatusKind.success)
        : overdue
        ? (l10n.fixedOverdueStatus, AppStatusKind.danger)
        : (bill.isIncome ? l10n.fixedIncomeUnreceived : l10n.fixedBillUnpaid, AppStatusKind.neutral);
    // The due date always sits beside the source's mark: the next one after paying, the missed one while overdue.
    final String? dueText = due == null ? null : l10n.fixedBillDueIn(_dueFormat.format(due));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        child: Row(
          children: <Widget>[
            // Only a bill with a due date has reminders to turn on or off.
            if (bill.hasDeadline)
              AppNotifyBadge(
                on: bill.remindOn,
                child: CategoryBadge(iconKey: bill.iconKey),
              )
            else
              CategoryBadge(iconKey: bill.iconKey),
            SizedBox(width: AppSpacing.w16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(bill.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette)),
                  if (hasWallet || dueText != null) ...<Widget>[
                    SizedBox(height: AppSpacing.h4),
                    // The source by its mark only; its name is on the detail screen.
                    Row(
                      children: <Widget>[
                        if (hasWallet) WalletMark(walletId: bill.walletId, size: AppSpacing.walletMarkSmall),
                        if (hasWallet && dueText != null) SizedBox(width: AppSpacing.w8),
                        if (dueText != null)
                          Flexible(
                            child: Text(
                              dueText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular),
                            ),
                          ),
                      ],
                    ),
                  ],
                  // The status on a line of its own, always shown.
                  SizedBox(height: AppSpacing.h4),
                  AppStatusPill(label: statusText, kind: statusKind),
                ],
              ),
            ),
            if (amount != null) ...<Widget>[
              SizedBox(width: AppSpacing.w12),
              Text(
                '${MoneyUtils.format(amount)}${l10n.currencySuffix}',
                style: AppTypography.amount(palette).copyWith(color: palette.amountColor(income: bill.isIncome, fixedBill: true)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
