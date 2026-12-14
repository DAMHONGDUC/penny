import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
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

/// Recurring expenses and incomes, one kind at a time, most used first: a tap opens the detail.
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
    final List<SavedQr> items = (bills.value ?? const <SavedQr>[]).where((SavedQr bill) => bill.kind == _kind).toList();
    final bool income = _kind == CategoryKind.income;
    final List<SavedQr> all = bills.value ?? const <SavedQr>[];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.fixedBillsTitle, large: true),
      body: SafeArea(
        child: AppRefresh(
          screen: 'fixed bills',
          providers: <ProviderOrFamily>[savedQrsProvider],
          child: ListView(
            physics: AppRefresh.physics,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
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
              SizedBox(height: AppSpacing.h12),
              if (bills.hasValue && items.isEmpty)
                AppEmptyState(icon: income ? AppIcons.fixedBill : AppIcons.qr, title: income ? l10n.fixedIncomeEmpty : l10n.fixedBillsEmpty),
              if (items.isNotEmpty)
                AppCard(
                  child: Column(
                    children: <Widget>[
                      for (final (int index, SavedQr bill) in items.indexed) ...<Widget>[
                        if (index > 0) const AppDivider(),
                        FixedBillTile(bill: bill, onTap: () => context.push('${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${bill.id}')),
                      ],
                    ],
                  ),
                ),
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
