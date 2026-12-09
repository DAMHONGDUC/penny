import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/presentation/bills_screen.dart';
import '../domain/entities/transaction_record.dart';
import '../providers.dart';
import 'widgets/month_header.dart';
import 'widgets/transaction_tile.dart';

enum TransactionsView { list, bills }

/// Transactions tab (15): the month as a list, or its bills as photos; search at the top.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  TransactionsView _view = TransactionsView.list;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(child: Text(l10n.navTransactions, style: AppTypography.title(palette))),
                      AppRoundButton(icon: AppIcons.search, label: l10n.searchTitle, onTap: () => context.push(AppRoutes.search)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // The list / bills switch stays on top while the month scrolls under it.
          PinnedHeaderSliver(
            child: ColoredBox(
              color: palette.background,
              child: Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, AppSpacing.h8),
                child: AppSegmented<TransactionsView>(
                  segments: <AppSegment<TransactionsView>>[
                    AppSegment<TransactionsView>(TransactionsView.list, l10n.txList),
                    AppSegment<TransactionsView>(TransactionsView.bills, l10n.txBills),
                  ],
                  selected: _view,
                  onChanged: (TransactionsView view) => setState(() => _view = view),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h4, AppSpacing.gutter, AppSpacing.h4),
            sliver: const SliverToBoxAdapter(child: Align(alignment: Alignment.centerLeft, child: MonthHeader(compact: true))),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.navClearance),
            sliver: _view == TransactionsView.list ? const _MonthList() : const BillsGrid(),
          ),
        ],
      ),
    );
  }
}

class _MonthList extends ConsumerWidget {
  const _MonthList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<TransactionRecord>> records = ref.watch(monthTransactionsProvider(ref.watch(selectedMonthProvider)));
    final List<TransactionRecord> items = records.value ?? const <TransactionRecord>[];

    if (records.hasValue && items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.h48),
          child: Column(
            children: <Widget>[
              Text(l10n.homeEmptyTitle, textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette)),
              SizedBox(height: AppSpacing.h4),
              Text(l10n.homeEmptyBody, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
            ],
          ),
        ),
      );
    }

    return SliverList.builder(
      itemCount: items.length,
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
        child: TransactionTile(record: items[index], onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${items[index].id}')),
      ),
    );
  }

  Future<bool> _delete(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(transactionActionsProvider).delete(record);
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
