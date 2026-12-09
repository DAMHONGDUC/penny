import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/month_summary.dart';
import '../domain/entities/transaction_record.dart';
import '../providers.dart';
import 'widgets/balance_card.dart';
import 'widgets/month_header.dart';
import 'widgets/transaction_tile.dart';

/// Overview (02): the month's balance card, then its transactions newest first.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final AsyncValue<List<TransactionRecord>> records = ref.watch(monthTransactionsProvider(monthKey));
    final MonthSummary summary = ref.watch(monthSummaryProvider(monthKey)).value ?? MonthSummary.of(const <TransactionRecord>[]);
    final List<TransactionRecord> items = records.value ?? const <TransactionRecord>[];

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h16, AppSpacing.w8, AppSpacing.h8),
            sliver: const SliverToBoxAdapter(child: MonthHeader()),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            sliver: SliverToBoxAdapter(child: BalanceCard(summary: summary)),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.sectionGap, AppSpacing.gutter, AppSpacing.h8),
            sliver: SliverToBoxAdapter(child: AppSectionHeader(l10n.homeRecent.toUpperCase())),
          ),
          if (records.hasValue && items.isEmpty) const SliverFillRemaining(hasScrollBody: false, child: _EmptyMonth()),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.h24),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (BuildContext _, int _) => const AppDivider(),
              itemBuilder: (BuildContext context, int index) => Dismissible(
                key: ValueKey<String>(items[index].id),
                direction: DismissDirection.endToStart,
                background: ColoredBox(
                  color: palette.danger,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(padding: EdgeInsets.only(right: AppSpacing.w20), child: AppIcon(AppIcons.delete, color: palette.onPrimary)),
                  ),
                ),
                // The row goes only once the delete landed; on failure it stays where it was.
                confirmDismiss: (DismissDirection _) => _delete(context, ref, items[index]),
                child: TransactionTile(record: items[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _delete(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(transactionRepositoryProvider).delete(record.id);
      if (context.mounted) AppNotice(message: l10n.homeDeleted).show(context);

      return true;
    } catch (error) {
      // The repository logged it with its stack.
      AppLogger.warning(LogFlow.transactions, 'delete not done', <String, Object?>{'id': record.id, 'error': error.toString()});
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);

      return false;
    }
  }
}

class _EmptyMonth extends StatelessWidget {
  const _EmptyMonth();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h32),
      child: Column(
        children: <Widget>[
          AppIcon(AppIcons.add, size: AppIconSize.large, color: palette.primary),
          SizedBox(height: AppSpacing.h12),
          Text(l10n.homeEmptyTitle, textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette)),
          SizedBox(height: AppSpacing.h4),
          Text(l10n.homeEmptyBody, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
        ],
      ),
    );
  }
}
