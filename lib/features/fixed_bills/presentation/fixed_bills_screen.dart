import 'package:flutter/rendering.dart' show SliverConstraints;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/app_floating_button.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_reorder.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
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

/// Recurring expenses and incomes, one kind at a time, in the order the user set: a tap opens the detail,
/// holding a row moves it, the floating plus adds one of the kind on show.
class FixedBillsScreen extends ConsumerStatefulWidget {
  const FixedBillsScreen({super.key});

  @override
  ConsumerState<FixedBillsScreen> createState() => _FixedBillsScreenState();
}

class _FixedBillsScreenState extends ConsumerState<FixedBillsScreen> {
  CategoryKind _kind = CategoryKind.expense;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<SavedQr>> bills = ref.watch(savedQrsProvider);
    final List<SavedQr> all = bills.value ?? const <SavedQr>[];
    final List<SavedQr> items = all.where((SavedQr bill) => bill.kind == _kind).toList();
    final bool income = _kind == CategoryKind.income;
    final Radius corner = Radius.circular(AppSpacing.r24);
    final EdgeInsets gutter = EdgeInsets.symmetric(horizontal: AppSpacing.gutter);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.fixedBillsTitle, large: true),
      body: AppFloatingAdd(
        label: income ? l10n.fixedIncomeAdd : l10n.fixedBillAdd,
        onAdd: () => context.push('${AppRoutes.fixedBill}?${AppRoutes.kindParam}=${_kind.name}'),
        child: SafeArea(
          // Rows scroll on under the floating button, to the screen's edge.
          bottom: false,
          child: AppRefresh(
            screen: 'fixed bills',
            providers: <ProviderOrFamily>[savedQrsProvider],
            child: CustomScrollView(
              physics: AppRefresh.physics,
              slivers: <Widget>[
                // Both totals stay on show whichever kind the switch lists; they scroll away under the pinned switch.
                if (all.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h12),
                    sliver: SliverToBoxAdapter(child: FixedTotalsCard(bills: all)),
                  ),
                // The switch stays on top while the rows scroll under it, with a hairline once something is under it.
                SliverLayoutBuilder(
                  builder: (BuildContext _, SliverConstraints scroll) => PinnedHeaderSliver(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.background,
                        border: Border(bottom: BorderSide(color: scroll.scrollOffset > 0 ? palette.line : palette.background, width: AppSpacing.hairline)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                        child: AppSegmented<CategoryKind>(
                          segments: <AppSegment<CategoryKind>>[
                            AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
                            AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
                          ],
                          selected: _kind,
                          onChanged: (CategoryKind kind) => setState(() => _kind = kind),
                        ),
                      ),
                    ),
                  ),
                ),
                if (items.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, AppSpacing.h4),
                    sliver: SliverToBoxAdapter(
                      child: AppSectionHeader(
                        income ? l10n.fixedIncomeListTitle : l10n.fixedExpenseListTitle,
                        info: AppInfoButton(title: l10n.fixedBillsTitle, message: l10n.fixedReorderHint),
                      ),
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
                      sliver: AppReorderList<SavedQr>(
                        items: items,
                        idOf: (SavedQr bill) => bill.id,
                        itemBuilder: (SavedQr bill) => FixedBillTile(bill: bill, onTap: () => context.push('${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${bill.id}')),
                        onReorder: (List<SavedQr> moved) => ref.read(savedQrRepositoryProvider).reorder(moved.map((SavedQr bill) => bill.id).toList()),
                      ),
                    ),
                  ),
                if (bills.hasValue && items.isEmpty)
                  AppEmptyFill(clearance: AppFloatingButton.clearance(context, overBar: false), empty: AppEmptyState(icon: income ? AppIcons.fixedBill : AppIcons.qr, title: income ? l10n.fixedIncomeEmpty : l10n.fixedBillsEmpty))
                else
                  SliverToBoxAdapter(child: SizedBox(height: AppFloatingButton.clearance(context, overBar: false))),
              ],
            ),
          ),
        ),
      ),
    );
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
