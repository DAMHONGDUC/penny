import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/presentation/bills_screen.dart';
import '../domain/entities/transaction_record.dart';
import '../domain/transaction_list_filter.dart';
import '../providers.dart';
import 'widgets/date_range_sheet.dart';
import 'widgets/transaction_filter_sheet.dart';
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
          // The list / bills switch, then the filter button with one chip per filter group, stay on top while the month scrolls under them.
          PinnedHeaderSliver(
            child: ColoredBox(
              color: palette.background,
              child: Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, AppSpacing.h8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppSegmented<TransactionsView>(
                      segments: <AppSegment<TransactionsView>>[
                        AppSegment<TransactionsView>(TransactionsView.list, l10n.txList),
                        AppSegment<TransactionsView>(TransactionsView.bills, l10n.txBills),
                      ],
                      selected: _view,
                      onChanged: (TransactionsView view) => setState(() => _view = view),
                    ),
                    SizedBox(height: AppSpacing.h8),
                    const _FilterRow(),
                  ],
                ),
              ),
            ),
          ),
          // No month title: the Ngày chip names the month or the range on show.
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h4, AppSpacing.gutter, AppSpacing.navClearance(context)),
            sliver: _view == TransactionsView.list ? const _MonthList() : BillsGrid(filter: ref.watch(transactionListFilterProvider)),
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
    final AsyncValue<List<TransactionRecord>> records = ref.watch(listedTransactionsProvider);
    final TransactionListFilter filter = ref.watch(transactionListFilterProvider);
    final List<TransactionRecord> all = records.value ?? const <TransactionRecord>[];
    final List<TransactionRecord> items = filter.apply(all);

    if (records.hasValue && all.isNotEmpty && items.isEmpty) return const SliverToBoxAdapter(child: _NoMatch());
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

/// The whole filter sheet, or with [only] the small sheet behind one chip.
Future<void> _openFilter(BuildContext context, {TxFilterGroup? only}) => AppSheet(child: TransactionFilterSheet(only: only)).show<void>(context);

/// Round filter button with how many groups are on.
class _FilterButton extends ConsumerWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = ref.watch(transactionListFilterProvider).activeCount;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Semantics(
          button: true,
          label: count == 0 ? l10n.filterButton : l10n.filterButtonActive(count),
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openFilter(context),
            child: SizedBox(
              width: AppSpacing.touchTarget,
              height: AppSpacing.touchTarget,
              child: Center(
                child: Container(
                  width: AppSpacing.chipHeight,
                  height: AppSpacing.chipHeight,
                  decoration: BoxDecoration(color: palette.chip, shape: BoxShape.circle),
                  child: Center(child: AppIcon(AppIcons.filter, size: AppIconSize.small, color: palette.ink)),
                ),
              ),
            ),
          ),
        ),
        if (count > 0)
          Positioned(
            top: AppSpacing.h2,
            right: 0,
            child: ExcludeSemantics(
              child: Container(
                constraints: BoxConstraints(minWidth: AppSpacing.h16, minHeight: AppSpacing.h16),
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
                decoration: BoxDecoration(color: palette.primary, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
                child: Center(child: Text('$count', style: AppTypography.captionStrong(palette).copyWith(color: palette.onPrimary))),
              ),
            ),
          ),
      ],
    );
  }
}

/// The filter button, then one chip per group in the order people reach for them; each chip opens that group alone.
/// An active chip is tinted and shows its value; its sheet's Reset clears it. An idle one shows the group name.
class _FilterRow extends ConsumerWidget {
  const _FilterRow();

  static final DateFormat _day = DateFormat('dd/MM');

  static const List<TxFilterGroup> order = <TxFilterGroup>[
    TxFilterGroup.days,
    TxFilterGroup.status,
    TxFilterGroup.amount,
    TxFilterGroup.kind,
    TxFilterGroup.categories,
    TxFilterGroup.wallets,
    TxFilterGroup.bill,
    TxFilterGroup.sort,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionListFilter filter = ref.watch(transactionListFilterProvider);
    final List<TransactionRecord> records = ref.watch(listedTransactionsProvider).value ?? const <TransactionRecord>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Map<String, String> categories = <String, String>{for (final TransactionRecord r in records) r.categoryId: r.categoryName};
    final TransactionListFilterController controller = ref.read(transactionListFilterProvider.notifier);
    final List<TxFilterGroup> active = filter.activeGroups;

    // A plain row, not a lazy list: about ten chips, and each must exist for screen readers.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          const _FilterButton(),
          SizedBox(width: AppSpacing.w8),
          if (active.length > 1) ...<Widget>[
            _Tag(label: l10n.filterClear, onTap: controller.clear, opens: false),
            SizedBox(width: AppSpacing.w8),
          ],
          for (final TxFilterGroup group in order) ...<Widget>[
            _Tag(
              label: active.contains(group)
                  ? _label(l10n, filter, group, categories, wallets)
                  : (group == TxFilterGroup.days ? _monthName(l10n, ref.watch(selectedMonthProvider)) : _groupName(l10n, group)),
              onTap: group == TxFilterGroup.days ? () => _pickRange(context, ref) : () => _openFilter(context, only: group),
              active: active.contains(group),
            ),
            SizedBox(width: AppSpacing.w8),
          ],
        ],
      ),
    );
  }

  /// A whole month or year reads as its name; any other span as its first and last day.
  static String _daysLabel(AppLocalizations l10n, DateTime start, DateTime end) {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final int? year = DateSpans.yearOf(start, end, today);
    final DateTime? month = DateSpans.monthOf(start, end, today);

    if (year != null) return l10n.rangeYear('$year');
    if (month != null) return _monthName(l10n, MonthUtils.keyOf(month));

    return '${_day.format(start)} – ${_day.format(end)}';
  }

  /// The month on show, with its year only when it is not this year.
  static String _monthName(AppLocalizations l10n, String monthKey) {
    final DateTime start = MonthUtils.startOf(monthKey);
    final String month = l10n.homeMonth(start.month);

    return start.year == DateTime.now().year ? month : '$month · ${start.year}';
  }

  /// The Ngày chip goes straight to the range picker; the full filter sheet is one tap further.
  static Future<void> _pickRange(BuildContext context, WidgetRef ref) async {
    final TransactionListFilter filter = ref.read(transactionListFilterProvider);
    final DateTime? from = filter.from;
    final DateTimeRange? picked = await DateRangeSheet.show(
      context,
      onClear: () => ref.read(transactionListFilterProvider.notifier).remove(TxFilterGroup.days),
      initial: from == null ? null : DateTimeRange(start: from, end: filter.to ?? from),
      opensOn: from == null ? MonthUtils.startOf(ref.read(selectedMonthProvider)) : null,
    );

    if (picked == null) return;
    ref.read(transactionListFilterProvider.notifier).set(ref.read(transactionListFilterProvider).withDays(picked.start, picked.end));
  }

  static String _groupName(AppLocalizations l10n, TxFilterGroup group) => switch (group) {
        TxFilterGroup.sort => l10n.filterSort,
        TxFilterGroup.kind => l10n.filterKind,
        TxFilterGroup.status => l10n.filterStatus,
        TxFilterGroup.bill => l10n.filterPhoto,
        TxFilterGroup.amount => l10n.filterAmount,
        TxFilterGroup.days => l10n.filterDays,
        TxFilterGroup.categories => l10n.filterCategories,
        TxFilterGroup.wallets => l10n.filterWallets,
      };

  static String _label(AppLocalizations l10n, TransactionListFilter f, TxFilterGroup group, Map<String, String> categories, List<Wallet> wallets) {
    String several(Set<String> ids, String Function(String id) name) =>
        ids.length == 1 ? name(ids.first) : l10n.filterCountMore(name(ids.first), ids.length - 1);
    String money(int amount) => '${MoneyUtils.format(amount)} ${l10n.currencySuffix}';

    return switch (group) {
      TxFilterGroup.sort => switch (f.sort) {
          TxSort.newest => l10n.sortNewest,
          TxSort.oldest => l10n.sortOldest,
          TxSort.largest => l10n.sortLargest,
          TxSort.smallest => l10n.sortSmallest,
        },
      TxFilterGroup.kind => f.kind == TxKindFilter.income ? l10n.addIncome : l10n.addExpense,
      TxFilterGroup.status => f.status == TxStatusFilter.pending ? l10n.statusPending : l10n.statusPaid,
      TxFilterGroup.bill => f.bill == TxBillFilter.withPhoto ? l10n.filterWithPhoto : l10n.filterWithoutPhoto,
      TxFilterGroup.categories => several(f.categoryIds, (String id) => categories[id] ?? id),
      TxFilterGroup.wallets => several(f.walletIds, (String id) => wallets.where((Wallet w) => w.id == id).firstOrNull?.name ?? id),
      TxFilterGroup.amount => f.minAmount != null && f.maxAmount != null
          ? '${MoneyUtils.format(f.minAmount!)} – ${money(f.maxAmount!)}'
          : (f.minAmount != null ? l10n.filterAmountFrom(money(f.minAmount!)) : l10n.filterAmountTo(money(f.maxAmount!))),
      TxFilterGroup.days => _daysLabel(l10n, f.from ?? f.to!, f.to ?? f.from!),
    };
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.onTap, this.active = false, this.opens = true});

  final String label;
  final VoidCallback onTap;

  /// The group is filtering: tinted, outlined, and read as selected.
  final bool active;

  /// An arrow after the label: the chip opens a choice rather than doing something.
  final bool opens;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    // Drawn 32 tall, tapped 44 tall: the row stays compact and the target stays reachable.
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: AppSpacing.chipHeight,
              padding: EdgeInsets.only(left: AppSpacing.w12, right: opens ? AppSpacing.w8 : AppSpacing.w12),
              decoration: BoxDecoration(
                color: active ? palette.accentSoft : palette.chip,
                borderRadius: BorderRadius.circular(AppSpacing.rPill),
                border: Border.all(color: active ? palette.primary : palette.chip),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(label, style: AppTypography.captionStrong(palette).copyWith(color: active ? palette.primary : palette.ink)),
                  if (opens) ...<Widget>[
                    SizedBox(width: AppSpacing.w2),
                    AppIcon(AppIcons.expand, size: AppIconSize.small, color: active ? palette.primary : palette.muted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The month has rows, but none pass the filter.
class _NoMatch extends ConsumerWidget {
  const _NoMatch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.h48),
      child: Column(
        children: <Widget>[
          AppIcon(AppIcons.filter, size: AppIconSize.large, color: palette.muted),
          SizedBox(height: AppSpacing.h12),
          Text(l10n.filterNoMatch, textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette)),
          TextButton(
            onPressed: ref.read(transactionListFilterProvider.notifier).clear,
            child: Text(l10n.filterClear, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
          ),
        ],
      ),
    );
  }
}
