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

/// The one category picker, a card of its own: the pick row, then two rows of tiles, most used first when it opens.
/// Tiles keep their slots: a tap only marks one, a pick from the sheet takes the last slot; [suggested] tags a pick the app made.
class CategoryPickerCard extends ConsumerStatefulWidget {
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
  ConsumerState<CategoryPickerCard> createState() => _CategoryPickerCardState();
}

class _CategoryPickerCardState extends ConsumerState<CategoryPickerCard> {
  /// The tiles' ids, slot by slot, fixed once the list and history have loaded; another kind or month starts over.
  List<String>? _slots;
  (CategoryKind, String)? _slotsFor;

  CategoryKind get kind => widget.kind;
  String? get selectedId => widget.selectedId;
  ValueChanged<Category> get onSelected => widget.onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final String month = MonthUtils.keyOf(widget.at);
    final AsyncValue<List<Category>> listed = ref.watch(monthCategoriesProvider((month, kind)));
    final List<Category> categories = listed.value ?? const <Category>[];
    // Whole days, so the range stays one provider all day long.
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final AsyncValue<List<TransactionRecord>> past = ref.watch(rangeTransactionsProvider((today.subtract(CategorySuggest.lookBack), today.add(const Duration(days: 1)))));
    final List<Category> ranked = CategorySuggest.byUse(past.value ?? const <TransactionRecord>[], categories);

    if (_slotsFor != (kind, month)) {
      _slotsFor = (kind, month);
      _slots = null;
    }
    final List<String> slots = CategorySuggest.slots(previous: _slots, ranked: ranked, selectedId: selectedId, count: CategoryGrid.twoRows - 1);

    // Ranked once both have loaded; until then the order may still change as they arrive.
    if (listed.hasValue && past.hasValue) _slots = slots;
    final Map<String, Category> byId = <String, Category>{for (final Category c in categories) c.id: c};
    final List<Category> ordered = <Category>[
      for (final String id in slots) ?byId[id],
      for (final Category c in ranked) if (!slots.contains(c.id)) c,
    ];

    final Category? selected = byId[selectedId];
    final CategoryGrid grid = CategoryGrid(
      categories: ordered,
      selectedId: selectedId,
      addLabel: l10n.addNewCategory,
      visible: CategoryGrid.twoRows,
      onSelected: onSelected,
      onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${kind.name}'),
      onMore: widget.switchKind ? () => _openSheet(context) : null,
    );

    // The pick row on top, a full-width divider, then the suggestions.
    return AppCard(
      child: Column(
        children: <Widget>[
          AppRow(
            label: l10n.detailCategory,
            onTap: () => widget.switchKind ? _openSheet(context) : grid.showAll(context),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.suggested && selected != null) ...<Widget>[AppTagPill(label: l10n.confirmSuggested), SizedBox(width: AppSpacing.w8)],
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
    final Category? picked = await TransactionEditSheets.categoryFor(context, kind: kind, at: widget.at, selectedId: selectedId);

    if (picked != null) onSelected(picked);
  }
}
