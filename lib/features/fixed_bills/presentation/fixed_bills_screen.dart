import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../domain/saved_qr.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import 'fixed_bill_tile.dart';

/// Recurring expenses and incomes, one kind at a time, in the order the user set: a tap opens the detail.
/// Edit mode ("Edit" or holding a row) gives rows a handle to drag, like the sources list; "Done" leaves it.
class FixedBillsScreen extends ConsumerStatefulWidget {
  const FixedBillsScreen({super.key});

  @override
  ConsumerState<FixedBillsScreen> createState() => _FixedBillsScreenState();
}

class _FixedBillsScreenState extends ConsumerState<FixedBillsScreen> {
  CategoryKind _kind = CategoryKind.expense;

  bool _editing = false;

  /// The order just dropped, shown until the saved order comes back so the row does not jump back first.
  List<String>? _order;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<SavedQr>> bills = ref.watch(savedQrsProvider);
    final List<SavedQr> all = bills.value ?? const <SavedQr>[];
    final List<SavedQr> saved = all.where((SavedQr bill) => bill.kind == _kind).toList();
    final Map<String, SavedQr> byId = <String, SavedQr>{for (final SavedQr bill in saved) bill.id: bill};
    final List<String>? order = _order;
    final List<SavedQr> items = order != null && order.length == saved.length ? order.map((String id) => byId[id]).whereType<SavedQr>().toList() : saved;
    final bool income = _kind == CategoryKind.income;
    final Radius corner = Radius.circular(AppSpacing.r24);
    final EdgeInsets gutter = EdgeInsets.symmetric(horizontal: AppSpacing.gutter);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.fixedBillsTitle, large: true),
      body: SafeArea(
        child: AppRefresh(
          screen: 'fixed bills',
          providers: <ProviderOrFamily>[savedQrsProvider],
          child: CustomScrollView(
            physics: AppRefresh.physics,
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, 0),
                sliver: SliverList.list(
                  children: <Widget>[
                    // Both totals stay on show whichever kind the switch lists.
                    if (all.isNotEmpty) ...<Widget>[FixedTotalsCard(bills: all), SizedBox(height: AppSpacing.sectionGap)],
                    AppSegmented<CategoryKind>(
                      segments: <AppSegment<CategoryKind>>[
                        AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
                        AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
                      ],
                      selected: _kind,
                      onChanged: (CategoryKind kind) => setState(() => _kind = kind),
                    ),
                    SizedBox(height: AppSpacing.sectionGap),
                    if (items.isNotEmpty) ...<Widget>[
                      AppSectionHeader(
                        income ? l10n.fixedIncomeListTitle : l10n.fixedExpenseListTitle,
                        info: AppInfoButton(title: l10n.fixedBillsTitle, message: _editing ? l10n.fixedReorderEditHint : l10n.fixedReorderHint),
                        // Edit / Done across from the title; one row has nothing to reorder.
                        action: items.length < 2
                            ? null
                            : TextButton(
                                onPressed: () => setState(() => _editing = !_editing),
                                child: Text(
                                  _editing ? l10n.categoriesDone : l10n.commonEdit,
                                  style: AppTypography.bodyStrong(palette).copyWith(color: palette.primary),
                                ),
                              ),
                      ),
                      SizedBox(height: AppSpacing.h12),
                    ],
                  ],
                ),
              ),
              if (items.isNotEmpty)
                SliverPadding(
                  padding: gutter,
                  sliver: DecoratedSliver(
                    // Drawn as AppCard draws a card.
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.all(corner),
                      border: palette.surface == palette.background ? Border.all(color: palette.line, width: AppSpacing.hairline) : null,
                    ),
                    sliver: _list(items, corner),
                  ),
                ),
              if (bills.hasValue && items.isEmpty)
                AppEmptyFill(empty: AppEmptyState(icon: income ? AppIcons.fixedBill : AppIcons.qr, title: income ? l10n.fixedIncomeEmpty : l10n.fixedBillsEmpty))
              else
                SliverToBoxAdapter(child: SizedBox(height: AppSpacing.h16)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(
            label: income ? l10n.fixedIncomeAdd : l10n.fixedBillAdd,
            variant: AppButtonVariant.secondary,
            icon: AppIcons.add,
            onPressed: () => context.push('${AppRoutes.fixedBill}?${AppRoutes.kindParam}=${_kind.name}'),
          ),
        ],
      ),
    );
  }

  /// The kind's rows, reorderable; the first and last keep the card's rounded corners.
  Widget _list(List<SavedQr> items, Radius corner) {
    final AppPalette palette = context.palette;

    return SliverReorderableList(
      itemCount: items.length,
      onReorderStart: (int _) {
        // Holding a row into edit mode is felt firmly, once; a row moved in edit mode only clicks.
        if (_editing) {
          AppMotion.selection();
        } else {
          AppMotion.hold();
          setState(() => _editing = true);
        }
      },
      onReorderItem: (int from, int to) => _reorder(items, from, to),
      // The lifted row stays flat: an edge, no shadow.
      proxyDecorator: (Widget child, int _, Animation<double> _) => Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(corner),
          side: BorderSide(color: palette.line, width: AppSpacing.hairline),
        ),
        child: child,
      ),
      itemBuilder: (BuildContext context, int index) {
        final SavedQr bill = items[index];
        final Widget row = Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.vertical(top: index == 0 ? corner : Radius.zero, bottom: index == items.length - 1 ? corner : Radius.zero),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              if (index > 0) const AppDivider(),
              FixedBillTile(bill: bill, editing: _editing, onTap: () => context.push('${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${bill.id}')),
            ],
          ),
        );

        // In edit mode a row moves as soon as it is dragged; otherwise it has to be held first.
        return KeyedSubtree(
          key: ValueKey<String>(bill.id),
          child: _editing ? ReorderableDragStartListener(index: index, child: row) : ReorderableDelayedDragStartListener(index: index, child: row),
        );
      },
    );
  }

  /// Moves a row, then saves the kind's whole list in its new order.
  Future<void> _reorder(List<SavedQr> items, int from, int to) async {
    final List<String> ids = items.map((SavedQr bill) => bill.id).toList();

    ids.insert(to, ids.removeAt(from));
    setState(() => _order = ids);
    try {
      await ref.read(savedQrRepositoryProvider).reorder(ids);
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => _order = null);
    }
  }
}

/// Every fixed income and every fixed expense added up for one period; an item whose amount is asked each time has none to add.
class FixedTotalsCard extends StatelessWidget {
  const FixedTotalsCard({super.key, required this.bills});

  final List<SavedQr> bills;

  /// The known amount of each item of [kind], summed.
  static int total(List<SavedQr> bills, CategoryKind kind) =>
      bills.where((SavedQr bill) => bill.kind == kind && bill.amountMode != AmountMode.ask).fold(0, (int sum, SavedQr bill) => sum + (bill.amount ?? 0));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool skipsAsked = bills.any((SavedQr bill) => bill.amountMode == AmountMode.ask);

    final int income = total(bills, CategoryKind.income);
    final int expense = total(bills, CategoryKind.expense);
    final int available = income - expense;
    final AppPalette palette = context.palette;

    return AppCardSection(
      title: l10n.fixedTotalsTitle,
      caption: skipsAsked ? l10n.fixedTotalsNote : null,
      // Income, then expense, then what is left: three equal columns split by hairlines.
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.h12),
        child: IntrinsicHeight(
          child: Row(
            children: <Widget>[
              Expanded(
                child: _Total(
                  label: l10n.fixedTotalIncome,
                  text: income == 0 ? MoneyUtils.format(0) : MoneyUtils.signed(income, isIncome: true),
                  color: palette.amountColor(income: true, fixedBill: true),
                ),
              ),
              VerticalDivider(width: 1, thickness: 1, color: palette.line),
              Expanded(
                child: _Total(
                  label: l10n.fixedTotalExpense,
                  text: expense == 0 ? MoneyUtils.format(0) : MoneyUtils.signed(expense, isIncome: false),
                  color: palette.amountColor(income: false, fixedBill: true),
                ),
              ),
              VerticalDivider(width: 1, thickness: 1, color: palette.line),
              Expanded(
                child: _Total(
                  label: l10n.fixedTotalAvailable,
                  text: available < 0 ? MoneyUtils.signed(-available, isIncome: false) : MoneyUtils.format(available),
                  color: available < 0 ? palette.expense : palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One total: its label over its figure, centred in its column; the figure shrinks to fit.
class _Total extends StatelessWidget {
  const _Total({required this.label, required this.text, required this.color});

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8),
      child: Column(
        children: <Widget>[
          Text(label, style: AppTypography.caption(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
          SizedBox(height: AppSpacing.h4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: AppTypography.amount(palette).copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
