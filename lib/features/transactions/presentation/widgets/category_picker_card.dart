import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../core/widgets/app_tag_pill.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../../categories/presentation/category_grid.dart';
import '../../../categories/providers.dart';
import '../../domain/category_suggest.dart';
import '../../domain/entities/transaction_record.dart';
import '../../providers.dart';
import 'row_value.dart';
import 'transaction_edit_sheets.dart';

/// The one category picker, a card of its own: the pick row, then two rows of tiles, most used first.
/// A tile picks in place; the row and "See all" open every category; [suggested] tags a pick the app made.
class CategoryPickerCard extends ConsumerWidget {
  const CategoryPickerCard({
    super.key,
    required this.kind,
    required this.at,
    required this.selectedId,
    required this.onSelected,
    this.suggested = false,
    this.switchKind = true,
  });

  final CategoryKind kind;

  /// The day the pick is for: its month holds the category list.
  final DateTime at;
  final String? selectedId;
  final ValueChanged<Category> onSelected;
  final bool suggested;

  /// "See all" opens the sheet with the expense / income switch; false keeps it to [kind].
  final bool switchKind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final List<Category> categories = ref.watch(monthCategoriesProvider((MonthUtils.keyOf(at), kind))).value ?? const <Category>[];
    // Whole days, so the range stays one provider all day long.
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final List<TransactionRecord> history =
        ref.watch(rangeTransactionsProvider((today.subtract(CategorySuggest.lookBack), today.add(const Duration(days: 1))))).value ?? const <TransactionRecord>[];

    final Category? selected = categories.where((Category c) => c.id == selectedId).firstOrNull;
    final CategoryGrid grid = CategoryGrid(
      categories: CategorySuggest.byUse(history, categories),
      selectedId: selectedId,
      addLabel: l10n.addNewCategory,
      visible: CategoryGrid.twoRows,
      onSelected: onSelected,
      onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${kind.name}'),
      onMore: switchKind ? () => _openSheet(context) : null,
    );

    // The pick row on top, a full-width divider, then the suggestions.
    return AppCard(
      child: Column(
        children: <Widget>[
          AppRow(
            label: l10n.detailCategory,
            onTap: () => switchKind ? _openSheet(context) : grid.showAll(context),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (suggested && selected != null) ...<Widget>[AppTagPill(label: l10n.confirmSuggested), SizedBox(width: AppSpacing.w8)],
                RowValue(
                  selected?.name ?? l10n.fixedBillPick,
                  placeholder: selected == null,
                  icon: selected == null ? null : AppIcons.forCategory(selected.iconKey),
                  iconColor: selected == null ? null : palette.categoryColor(selected.iconKey, tone: selected.tone),
                ),
              ],
            ),
          ),
          const AppDivider(),
          Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12), child: grid),
        ],
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final Category? picked = await TransactionEditSheets.categoryFor(context, kind: kind, at: at, selectedId: selectedId);

    if (picked != null) onSelected(picked);
  }
}
