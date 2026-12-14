import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_card_section.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../../categories/presentation/category_grid.dart';
import '../../../categories/providers.dart';
import '../../domain/category_suggest.dart';
import '../../domain/entities/transaction_record.dart';
import '../../providers.dart';
import 'transaction_edit_sheets.dart';

/// The one category picker: a card of its own with two rows of tiles, most used first, the rest behind "See all".
/// A tile picks in place; [suggested] marks a pick the app made, beside the title.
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
    final List<Category> categories = ref.watch(monthCategoriesProvider((MonthUtils.keyOf(at), kind))).value ?? const <Category>[];
    // Whole days, so the range stays one provider all day long.
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final List<TransactionRecord> history =
        ref.watch(rangeTransactionsProvider((today.subtract(CategorySuggest.lookBack), today.add(const Duration(days: 1))))).value ?? const <TransactionRecord>[];

    return AppCardSection(
      title: l10n.detailCategory,
      caption: suggested && selectedId != null ? l10n.confirmSuggested : null,
      captionColor: context.palette.primary,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        child: CategoryGrid(
          categories: CategorySuggest.byUse(history, categories),
          selectedId: selectedId,
          addLabel: l10n.addNewCategory,
          visible: CategoryGrid.twoRows,
          onSelected: onSelected,
          onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${kind.name}'),
          onMore: switchKind ? () => _openSheet(context) : null,
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final Category? picked = await TransactionEditSheets.categoryFor(context, kind: kind, at: at, selectedId: selectedId);

    if (picked != null) onSelected(picked);
  }
}
