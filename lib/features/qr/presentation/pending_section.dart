import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/presentation/category_badge.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';

/// One QR payment waiting for an answer (05): when it was scanned, what and how much, then Paid / Not this one.
class PendingCard extends ConsumerWidget {
  const PendingCard({super.key, required this.record});

  static final DateFormat _scannedAt = DateFormat('HH:mm · dd/MM');

  final TransactionRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppIcon(AppIcons.pending, size: AppIconSize.small, color: palette.primary),
                SizedBox(width: AppSpacing.w4),
                Flexible(
                  child: Text(
                    '${l10n.statusPending.toUpperCase()} · ${_scannedAt.format(record.occurredAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.overline(palette).copyWith(color: palette.primary, fontWeight: AppTypography.semibold),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.h8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(record.note.isEmpty ? record.categoryName : record.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette)),
                      Text(record.categoryName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption(palette)),
                    ],
                  ),
                ),
                Text(
                  MoneyUtils.signed(record.amount, isIncome: false),
                  style: AppTypography.title(palette).copyWith(fontFeatures: AppTypography.tabular, color: palette.amountColor(income: false, fixedBill: record.isFixedBill)),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.h12),
            Row(
              children: <Widget>[
                Expanded(child: AppButton(label: l10n.pendingPaid, onPressed: () => PendingActions.confirm(context, ref, record))),
                SizedBox(width: AppSpacing.actionGap),
                Expanded(child: AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.secondary, onPressed: () => PendingActions.reject(context, ref, record))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Paid X to Y?" shown when Penny comes back from the bank app.
class PendingSheet extends StatelessWidget {
  const PendingSheet({super.key, required this.record});

  final TransactionRecord record;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = record.note.isEmpty ? record.categoryName : record.note;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CategoryBadge(iconKey: record.categoryIcon, tone: record.categoryTone),
          SizedBox(height: AppSpacing.h12),
          Text(
            l10n.pendingQuestion('${MoneyUtils.format(record.amount)}${l10n.currencySuffix}', name),
            textAlign: TextAlign.center,
            style: AppTypography.title(palette),
          ),
          SizedBox(height: AppSpacing.h24),
          SizedBox(width: double.infinity, child: AppButton(label: l10n.pendingPaid, onPressed: () => context.pop(true))),
          SizedBox(height: AppSpacing.actionGap),
          SizedBox(
            width: double.infinity,
            child: AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.secondary, onPressed: () => context.pop(false)),
          ),
        ],
      ),
    );
  }
}

/// The two answers, shared by the Home rows and the resume sheet.
final class PendingActions {
  static Future<void> confirm(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(transactionActionsProvider).confirmPending(record, l10n: l10n);
      await AppMotion.success();
      if (context.mounted) AppNotice(message: l10n.pendingConfirmed).show(context);
    } catch (error) {
      // Logged with its stack by the repository.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  static Future<void> reject(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(transactionActionsProvider).rejectPending(record);
      if (context.mounted) AppNotice(message: l10n.pendingRemoved).show(context);
    } catch (error) {
      // Logged with its stack by the repository.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}
