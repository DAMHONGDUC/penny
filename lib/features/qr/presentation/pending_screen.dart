import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_refresh.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../receipt/presentation/receipt_intake.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import 'pending_section.dart';

/// Needs confirmation (05): every QR payment saved before the bank app opened, until the user answers.
/// Closes itself once nothing is left.
class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<TransactionRecord>> pending = ref.watch(pendingTransactionsProvider);
    final List<TransactionRecord> items = pending.value ?? const <TransactionRecord>[];

    ref.listen<AsyncValue<List<TransactionRecord>>>(pendingTransactionsProvider, (AsyncValue<List<TransactionRecord>>? _, AsyncValue<List<TransactionRecord>> next) {
      if ((next.value?.isEmpty ?? false) && context.canPop()) context.pop();
    });

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(context.android ? AppSpacing.w4 : AppSpacing.w16, AppSpacing.h12, AppSpacing.gutter, AppSpacing.h8),
              child: Row(
                children: <Widget>[
                  AppRoundButton(icon: AppIcons.backFor(context), label: l10n.commonBack, onTap: () => context.pop()),
                  SizedBox(width: AppSpacing.w8),
                  Expanded(child: Text(l10n.pendingTitle, style: AppTypography.title(palette))),
                ],
              ),
            ),
            Expanded(
              child: AppRefresh(
                screen: 'pending',
                providers: <ProviderOrFamily>[pendingTransactionsProvider],
                child: ListView.separated(
                  physics: AppRefresh.physics,
                  padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h24),
                  itemCount: items.length,
                  separatorBuilder: (BuildContext _, int _) {
                    return SizedBox(height: AppSpacing.h12);
                  },
                  itemBuilder: (BuildContext _, int index) {
                    return PendingCard(record: items[index]);
                  },
                ),
              ),
            ),
            // Android cannot read a receipt picture yet.
            if (!context.android) AppBottomActions(
              footer: l10n.pendingShareHint,
              actions: <Widget>[
                AppButton(label: l10n.receiptFromPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: () => ReceiptIntake.fromPhoto(context, ref)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
