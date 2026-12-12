import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/category.dart';
import 'category_badge.dart';

/// Five per row, the month's order, ending in a "+ Thêm" tile.
/// With [visible] set, it shows that many tiles, the last one "Khác" opening every category in a sheet.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.addLabel,
    required this.onSelected,
    required this.onAdd,
    this.visible,
  });

  static const int columns = 5;

  /// Tile height over width: circle, gap and two short lines of label.
  static const double tileAspect = 0.72;

  /// The catch-all category; it lives behind the "Khác" tile rather than beside it.
  static const String otherIconKey = 'other';

  final List<Category> categories;
  final String? selectedId;
  final String addLabel;
  final ValueChanged<Category> onSelected;
  final VoidCallback onAdd;

  /// Tiles shown before the rest move into the sheet; null shows them all.
  final int? visible;

  @override
  Widget build(BuildContext context) {
    final int? limit = visible;

    if (limit == null || categories.length < limit) {
      return _TileGrid(
        children: <Widget>[
          for (final Category category in categories) _CategoryTile(category: category, selectedId: selectedId, onSelected: onSelected),
          _Tile(label: addLabel, selected: false, onTap: onAdd, badge: const _AddBadge()),
        ],
      );
    }
    final Category? selected = categories.where((Category category) => category.id == selectedId).firstOrNull;
    final bool otherSelected = selected?.iconKey == otherIconKey;
    final List<Category> shown = categories.where((Category category) => category.iconKey != otherIconKey).take(limit - 1).toList();

    // A pick made in the sheet stays in sight, in the last slot.
    if (selected != null && !otherSelected && !shown.contains(selected)) shown[shown.length - 1] = selected;

    return _TileGrid(
      children: <Widget>[
        for (final Category category in shown) _CategoryTile(category: category, selectedId: selectedId, onSelected: onSelected),
        _Tile(
          label: AppLocalizations.of(context).categoryMore,
          selected: otherSelected,
          onTap: () => _openAll(context),
          badge: CategoryBadge(iconKey: otherIconKey, selected: otherSelected),
        ),
      ],
    );
  }

  Future<void> _openAll(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppPalette palette = context.palette;

    // The sheet returns the pick, or true for "+ Thêm"; the screen acts once it has closed.
    final Object? picked = await AppSheet(
      child: Builder(
        builder: (BuildContext sheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.categoryAllTitle, style: AppTypography.title(palette)),
            SizedBox(height: AppSpacing.h16),
            Flexible(
              child: SingleChildScrollView(
                child: CategoryGrid(
                  categories: categories,
                  selectedId: selectedId,
                  addLabel: addLabel,
                  onSelected: (Category category) => Navigator.of(sheet).pop(category),
                  onAdd: () => Navigator.of(sheet).pop(true),
                ),
              ),
            ),
          ],
        ),
      ),
    ).show<Object>(context);

    if (picked is Category) onSelected(picked);
    if (picked == true) onAdd();
  }
}

/// The five-column layout every tile sits in.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: CategoryGrid.columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.h12,
        crossAxisSpacing: AppSpacing.w4,
        childAspectRatio: CategoryGrid.tileAspect,
        children: children,
      );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selectedId, required this.onSelected});

  final Category category;
  final String? selectedId;
  final ValueChanged<Category> onSelected;

  @override
  Widget build(BuildContext context) => _Tile(
        label: category.name,
        selected: category.id == selectedId,
        onTap: () {
          AppMotion.selection();
          onSelected(category);
        },
        badge: CategoryBadge(iconKey: category.iconKey, selected: category.id == selectedId),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.selected, required this.onTap, required this.badge});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      // No ripple: the badge's own selected fill is the feedback.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: <Widget>[
            badge,
            SizedBox(height: AppSpacing.h4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: selected ? AppTypography.captionStrong(palette).copyWith(color: palette.ink) : AppTypography.caption(palette),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddBadge extends StatelessWidget {
  const _AddBadge();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Container(
      width: AppSpacing.categoryCircle,
      height: AppSpacing.categoryCircle,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: palette.dash)),
      child: Center(child: AppIcon(AppIcons.add, color: palette.muted)),
    );
  }
}
