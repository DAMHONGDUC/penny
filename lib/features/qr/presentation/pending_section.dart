import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/presentation/category_badge.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';

/// "Needs confirmation" on Home: QR payments saved before the bank app opened, until the user says they went through.
class PendingSection extends ConsumerWidget {
  const PendingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<TransactionRecord> pending = ref.watch(pendingTransactionsProvider).value ?? const <TransactionRecord>[];

    if (pending.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppSectionHeader(l10n.pendingHeader),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: Column(
              children: <Widget>[
                for (final (int index, TransactionRecord record) in pending.indexed) ...<Widget>[
                  if (index > 0) const AppDivider(),
                  _PendingRow(record: record),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingRow extends ConsumerWidget {
  const _PendingRow({required this.record});

  final TransactionRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.w16),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              CategoryBadge(iconKey: record.categoryIcon),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(record.note.isEmpty ? record.categoryName : record.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette)),
                    Row(
                      children: <Widget>[
                        AppIcon(AppIcons.pending, size: AppIconSize.small, color: palette.muted),
                        SizedBox(width: AppSpacing.w4),
                        Flexible(child: Text(l10n.statusPending, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption(palette))),
                      ],
                    ),
                  ],
                ),
              ),
              Text('${MoneyUtils.format(record.amount)}${l10n.currencySuffix}', style: AppTypography.amount(palette)),
            ],
          ),
          SizedBox(height: AppSpacing.h12),
          Row(
            children: <Widget>[
              Expanded(child: AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.secondary, onPressed: () => PendingActions.reject(context, ref, record))),
              SizedBox(width: AppSpacing.w8),
              Expanded(child: AppButton(label: l10n.pendingPaid, onPressed: () => PendingActions.confirm(context, ref, record))),
            ],
          ),
        ],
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
          CategoryBadge(iconKey: record.categoryIcon),
          SizedBox(height: AppSpacing.h12),
          Text(
            l10n.pendingQuestion('${MoneyUtils.format(record.amount)}${l10n.currencySuffix}', name),
            textAlign: TextAlign.center,
            style: AppTypography.title(palette),
          ),
          SizedBox(height: AppSpacing.h24),
          SizedBox(width: double.infinity, child: AppButton(label: l10n.pendingPaid, onPressed: () => context.pop(true))),
          SizedBox(height: AppSpacing.h8),
          SizedBox(
            width: double.infinity,
            child: AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.text, onPressed: () => context.pop(false)),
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
