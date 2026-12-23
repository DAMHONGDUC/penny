import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/category.dart';
import 'category_badge.dart';

/// Five per row, the month's order, in a Main and a Secondary section; "+ Add" ends Main, where a new category goes.
/// With [visible] set, it shows that many tiles, the last one "See all" opening every category in a sheet.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.addLabel,
    required this.onSelected,
    required this.onAdd,
    this.visible,
    this.onMore,
  });

  static const int columns = 5;

  /// Two rows: what an inline picker shows before "See all".
  static const int twoRows = columns * 2;

  /// The sections with something in them: (is Secondary, its categories in order).
  static List<(bool, List<Category>)> sectionsOf(Iterable<Category> categories) => <(bool, List<Category>)>[
    for (final bool secondary in const <bool>[false, true])
      if (categories.any((Category c) => c.secondary == secondary)) (secondary, categories.where((Category c) => c.secondary == secondary).toList()),
  ];

  /// A tile's height: circle, gap and two lines of label at the user's text size, however narrow the grid.
  static double tileExtent(BuildContext context) {
    final TextPainter label = TextPainter(
      // Laid out as the tile's Text lays it out: on the inherited style.
      text: TextSpan(text: 'A\nA', style: DefaultTextStyle.of(context).style.merge(AppTypography.captionStrong(context.palette))),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final double extent = AppSpacing.categoryCircle + AppSpacing.h4 + label.height;

    label.dispose();

    return extent;
  }

  final List<Category> categories;
  final String? selectedId;
  final String addLabel;
  final ValueChanged<Category> onSelected;
  final VoidCallback onAdd;

  /// Tiles shown before the rest move into the sheet; null shows them all.
  final int? visible;

  /// Opens a screen's own sheet from "See all"; null opens this grid's sheet of every category.
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final int? limit = visible;

    if (limit == null) {
      final List<(bool, List<Category>)> sections = sectionsOf(categories);

      if (sections.length > 1) return _sectioned(context, sections);
    }
    if (limit == null || categories.length < limit) {
      return _TileGrid(
        children: <Widget>[
          for (final Category category in categories) _CategoryTile(category: category, selectedId: selectedId, onSelected: onSelected),
          _Tile(label: addLabel, selected: false, onTap: onAdd, badge: const _IconBadge(AppIcons.add)),
        ],
      );
    }
    final Category? selected = categories.where((Category category) => category.id == selectedId).firstOrNull;
    final List<Category> shown = categories.take(limit - 1).toList();

    // A pick made in the sheet stays in sight, in the last slot.
    if (selected != null && !shown.contains(selected)) shown[shown.length - 1] = selected;

    return _TileGrid(
      children: <Widget>[
        for (final Category category in shown) _CategoryTile(category: category, selectedId: selectedId, onSelected: onSelected),
        _Tile(label: AppLocalizations.of(context).categoryMore, selected: false, onTap: onMore ?? () => showAll(context), badge: const _IconBadge(AppIcons.categories)),
      ],
    );
  }

  Widget _sectioned(BuildContext context, List<(bool, List<Category>)> sections) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final (int index, (bool secondary, List<Category> shown)) in sections.indexed) ...<Widget>[
          if (index > 0) SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(secondary ? l10n.categoriesSecondary : l10n.categoriesMain),
          SizedBox(height: AppSpacing.h12),
          _TileGrid(
            children: <Widget>[
              for (final Category category in shown) _CategoryTile(category: category, selectedId: selectedId, onSelected: onSelected),
              if (!secondary) _Tile(label: addLabel, selected: false, onTap: onAdd, badge: const _IconBadge(AppIcons.add)),
            ],
          ),
        ],
      ],
    );
  }

  /// Every category in a sheet; a pick goes to [onSelected], "+ Add" to [onAdd].
  Future<void> showAll(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppPalette palette = context.palette;

    // The sheet returns the pick, or true for "+ Add"; the screen acts once it has closed.
    final Object? picked = await AppSheet(
      child: Builder(
        builder: (BuildContext sheet) {
          return Column(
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
          );
        },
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
  Widget build(BuildContext context) {
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: CategoryGrid.columns,
            mainAxisSpacing: AppSpacing.h12,
            crossAxisSpacing: AppSpacing.w4,
            mainAxisExtent: CategoryGrid.tileExtent(context),
          ),
          children: children,
        );
      }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selectedId, required this.onSelected});

  final Category category;
  final String? selectedId;
  final ValueChanged<Category> onSelected;

  @override
  Widget build(BuildContext context) {
        return _Tile(
          label: category.name,
          selected: category.id == selectedId,
          onTap: () {
            AppMotion.selection();
            onSelected(category);
          },
          badge: CategoryBadge(iconKey: category.iconKey, tone: category.tone, selected: category.id == selectedId),
        );
      }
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
        // The field being typed in loses focus first, as on any row of a card.
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          onTap();
        },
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

/// A dashed ring around an action's icon: "+ Add" and "See all".
class _IconBadge extends StatelessWidget {
  const _IconBadge(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Container(
      width: AppSpacing.categoryCircle,
      height: AppSpacing.categoryCircle,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: palette.dash)),
      child: Center(child: AppIcon(icon, color: palette.muted)),
    );
  }
}
