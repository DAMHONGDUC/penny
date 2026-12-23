import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formats.dart';
import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../../wallets/domain/wallet_group.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_bottom_actions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_record.dart';
import '../../domain/transaction_list_filter.dart';
import '../../providers.dart';
import 'date_filter_chip.dart';
import '../../../../core/widgets/app_amount_input.dart';

/// Every way to narrow the month; edits a draft that Show results applies and Reset clears at once.
/// With [only], the small sheet behind one filter chip: that section alone, and Reset clears just it.
class TransactionFilterSheet extends ConsumerStatefulWidget {
  const TransactionFilterSheet({super.key, this.only});

  final TxFilterGroup? only;


  /// How far back the day range reaches.
  static const int yearsBack = 5;

  @override
  ConsumerState<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends ConsumerState<TransactionFilterSheet> {
  final TextEditingController _min = TextEditingController();
  final TextEditingController _max = TextEditingController();
  late TransactionListFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(transactionListFilterProvider);
    _min.text = _draft.minAmount == null ? '' : MoneyUtils.format(_draft.minAmount!);
    _max.text = _draft.maxAmount == null ? '' : MoneyUtils.format(_draft.maxAmount!);
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final List<TransactionRecord> records = ref.watch(listedTransactionsProvider).value ?? const <TransactionRecord>[];
    // Hidden sources only when they are already picked or the month used them.
    final List<Wallet> wallets = WalletGroup.offered(
      ref.watch(walletsProvider).value ?? const <Wallet>[],
      keep: <String?>{..._draft.walletIds, for (final TransactionRecord r in records) r.walletId},
    );
    final Map<String, String> categories = <String, String>{for (final TransactionRecord r in records) r.categoryId: r.categoryName};
    final TransactionListFilter draft = _withAmounts(_draft);
    final TxFilterGroup? only = widget.only;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * AppSheet.maxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(only == null ? l10n.filterTitle : _titleOf(l10n, only), style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h8),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: <_Section>[
                _Section(
                  group: TxFilterGroup.sort,
                  title: l10n.filterSort,
                  child: _Chips<TxSort>(
                    values: TxSort.values,
                    selected: <TxSort>{_draft.sort},
                    label: (TxSort s) => switch (s) {
                      TxSort.newest => l10n.sortNewest,
                      TxSort.oldest => l10n.sortOldest,
                      TxSort.largest => l10n.sortLargest,
                      TxSort.smallest => l10n.sortSmallest,
                    },
                    onTap: (TxSort s) => _update(sort: s),
                  ),
                ),
                _Section(
                  group: TxFilterGroup.kind,
                  title: l10n.filterKind,
                  child: _Chips<TxKindFilter>(
                    values: TxKindFilter.values,
                    selected: <TxKindFilter>{_draft.kind},
                    label: (TxKindFilter k) => switch (k) {
                      TxKindFilter.any => l10n.filterAll,
                      TxKindFilter.expense => l10n.addExpense,
                      TxKindFilter.income => l10n.addIncome,
                    },
                    onTap: (TxKindFilter k) => _update(kind: k),
                  ),
                ),
                _Section(
                  group: TxFilterGroup.status,
                  title: l10n.filterStatus,
                  child: _Chips<TxStatusFilter>(
                    values: TxStatusFilter.values,
                    selected: <TxStatusFilter>{_draft.status},
                    label: (TxStatusFilter s) => switch (s) {
                      TxStatusFilter.any => l10n.filterAll,
                      TxStatusFilter.paid => l10n.statusPaid,
                      TxStatusFilter.pending => l10n.filterPendingShort,
                    },
                    onTap: (TxStatusFilter s) => _update(status: s),
                  ),
                ),
                _Section(
                  group: TxFilterGroup.bill,
                  title: l10n.filterPhoto,
                  child: _Chips<TxBillFilter>(
                    values: TxBillFilter.values,
                    selected: <TxBillFilter>{_draft.bill},
                    label: (TxBillFilter b) => switch (b) {
                      TxBillFilter.any => l10n.filterAll,
                      TxBillFilter.withPhoto => l10n.filterWithPhoto,
                      TxBillFilter.withoutPhoto => l10n.filterWithoutPhoto,
                    },
                    onTap: (TxBillFilter b) => _update(bill: b),
                  ),
                ),
                _Section(
                  group: TxFilterGroup.amount,
                  title: l10n.filterAmount,
                  child: Row(
                    children: <Widget>[
                      Expanded(child: _AmountField(controller: _min, hint: l10n.filterMin, onChanged: () => setState(() {}))),
                      SizedBox(width: AppSpacing.w12),
                      Expanded(child: _AmountField(controller: _max, hint: l10n.filterMax, onChanged: () => setState(() {}))),
                    ],
                  ),
                ),
                _Section(
                  group: TxFilterGroup.days,
                  title: l10n.filterDays,
                  child: AppCard(
                    child: AppRow(
                      label: _draft.from == null
                          ? l10n.filterWholeMonth
                          : (_draft.to ?? _draft.from) == _draft.from
                              ? AppDateFormats.dayCompact.format(_draft.from!)
                              : '${AppDateFormats.dayCompact.format(_draft.from!)} – ${AppDateFormats.dayCompact.format(_draft.to!)}',
                      emphasized: true,
                      onTap: () => _pickDays(monthKey),
                      trailing: _draft.from == null
                          ? AppIcon(AppIcons.calendar, size: AppIconSize.small, color: palette.muted)
                          : IconButton(
                              tooltip: l10n.filterClear,
                              onPressed: () => setState(() => _draft = _draft.without(TxFilterGroup.days)),
                              icon: AppIcon(AppIcons.close, size: AppIconSize.small, color: palette.muted),
                            ),
                    ),
                  ),
                ),
                if (categories.isNotEmpty)
                  _Section(
                    group: TxFilterGroup.categories,
                    title: l10n.filterCategories,
                    child: _Chips<String>(
                      values: categories.keys.toList(),
                      selected: _draft.categoryIds,
                      label: (String id) => categories[id] ?? id,
                      onTap: (String id) => _update(categoryIds: _toggle(_draft.categoryIds, id)),
                    ),
                  ),
                if (wallets.isNotEmpty)
                  _Section(
                    group: TxFilterGroup.wallets,
                    title: l10n.filterWallets,
                    child: _Chips<String>(
                      values: wallets.map((Wallet w) => w.id).toList(),
                      selected: _draft.walletIds,
                      label: (String id) => wallets.where((Wallet w) => w.id == id).firstOrNull?.name ?? id,
                      leading: (String id) {
                        return WalletMark(walletId: id, size: AppSpacing.walletMarkSmall);
                      },
                      onTap: (String id) => _update(walletIds: _toggle(_draft.walletIds, id)),
                    ),
                  ),
              ].where((_Section section) => only == null || section.group == only).map((_Section section) {
                return only == null ? section : section.bare();
              }).toList(),
            ),
          ),
          AppBottomActions(
            inset: false,
            actions: <Widget>[
              AppButton(label: l10n.filterReset, variant: AppButtonVariant.secondary, onPressed: _reset),
              AppButton(label: l10n.filterShow, onPressed: () => _apply(draft)),
            ],
          ),
        ],
      ),
    );
  }

  static Set<String> _toggle(Set<String> current, String id) {
    final Set<String> next = <String>{...current};

    if (!next.remove(id)) next.add(id);

    return next;
  }

  /// The typed amounts, swapped when the user put the larger one first.
  TransactionListFilter _withAmounts(TransactionListFilter base) {
    final int? low = MoneyUtils.parse(_min.text);
    final int? high = MoneyUtils.parse(_max.text);
    final bool swap = low != null && high != null && low > high;

    return _copy(base, minAmount: swap ? high : low, maxAmount: swap ? low : high, setAmounts: true);
  }

  void _update({TxSort? sort, TxKindFilter? kind, TxStatusFilter? status, TxBillFilter? bill, Set<String>? categoryIds, Set<String>? walletIds}) =>
      setState(() => _draft = _copy(_draft, sort: sort, kind: kind, status: status, bill: bill, categoryIds: categoryIds, walletIds: walletIds));

  static TransactionListFilter _copy(
    TransactionListFilter f, {
    TxSort? sort,
    TxKindFilter? kind,
    TxStatusFilter? status,
    TxBillFilter? bill,
    Set<String>? categoryIds,
    Set<String>? walletIds,
    int? minAmount,
    int? maxAmount,
    bool setAmounts = false,
    DateTime? from,
    DateTime? to,
    bool setDays = false,
  }) =>
      TransactionListFilter(
        sort: sort ?? f.sort,
        kind: kind ?? f.kind,
        status: status ?? f.status,
        bill: bill ?? f.bill,
        categoryIds: categoryIds ?? f.categoryIds,
        walletIds: walletIds ?? f.walletIds,
        minAmount: setAmounts ? minAmount : f.minAmount,
        maxAmount: setAmounts ? maxAmount : f.maxAmount,
        from: setDays ? from : f.from,
        to: setDays ? to : f.to,
      );

  Future<void> _pickDays(String monthKey) async {
    final DateTime? from = _draft.from;

    // The same picker as the date chip; the pick lands in the draft until Show results.
    await DateFilterChip.pick(
      context,
      range: from == null ? null : (from, _draft.to ?? from),
      monthKey: monthKey,
      onChanged: ((DateTime, DateTime)? range) {
        if (!mounted) return;
        setState(() => _draft = range == null ? _draft.without(TxFilterGroup.days) : _copy(_draft, from: range.$1, to: range.$2, setDays: true));
      },
    );
  }

  /// Clears the draft (or just this chip's group) and applies it at once, as the user expects from Reset.
  void _reset() {
    final TxFilterGroup? only = widget.only;
    final TransactionListFilter current = ref.read(transactionListFilterProvider);

    _apply(only == null ? const TransactionListFilter() : current.without(only));
  }

  static String _titleOf(AppLocalizations l10n, TxFilterGroup group) => switch (group) {
        TxFilterGroup.sort => l10n.filterSort,
        TxFilterGroup.kind => l10n.filterKind,
        TxFilterGroup.status => l10n.filterStatus,
        TxFilterGroup.bill => l10n.filterPhoto,
        TxFilterGroup.amount => l10n.filterAmount,
        TxFilterGroup.days => l10n.filterDays,
        TxFilterGroup.categories => l10n.filterCategories,
        TxFilterGroup.wallets => l10n.filterWallets,
      };

  void _apply(TransactionListFilter draft) {
    ref.read(transactionListFilterProvider.notifier).set(draft);
    Navigator.of(context).pop();
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.group, required this.title, required this.child, this.showTitle = true});

  final TxFilterGroup group;
  final String title;
  final Widget child;

  /// Off in a one-section sheet, whose own title already names it.
  final bool showTitle;

  _Section bare() {
    return _Section(group: group, title: title, showTitle: false, child: child);
  }

  @override
  Widget build(BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(top: showTitle ? AppSpacing.h16 : AppSpacing.h8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (showTitle) ...<Widget>[Text(title, style: AppTypography.overline(context.palette)), SizedBox(height: AppSpacing.h8)],
              child,
            ],
          ),
        );
      }
}

class _Chips<T> extends StatelessWidget {
  const _Chips({required this.values, required this.selected, required this.label, required this.onTap, this.leading});

  final List<T> values;
  final Set<T> selected;
  final String Function(T value) label;
  final ValueChanged<T> onTap;

  /// A mark before each label, such as a wallet's logo.
  final Widget Function(T value)? leading;

  @override
  Widget build(BuildContext context) {
        return Wrap(
          spacing: AppSpacing.w8,
          runSpacing: AppSpacing.h8,
          children: <Widget>[
            for (final T value in values) AppChoiceChip(label: label(value), selected: selected.contains(value), onTap: () => onTap(value), leading: leading?.call(value)),
          ],
        );
      }
}

class _AmountField extends StatelessWidget {
  const _AmountField({required this.controller, required this.hint, required this.onChanged});

  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
        return AppAmountField(
          controller: controller,
          // A bound of a range, not money in or out: no sign.
          kind: AmountKind.plain,
          size: AmountFieldSize.box,
          textAlign: TextAlign.start,
          hint: hint,
          onChanged: (String _) => onChanged(),
        );
      }
}
