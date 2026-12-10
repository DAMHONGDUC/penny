import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_primitives.dart';
import '../domain/entities/category.dart';
import 'category_badge.dart';

/// Five per row, the month's order, ending in a "+ Thêm" tile.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.categories, required this.selectedId, required this.addLabel, required this.onSelected, required this.onAdd});

  static const int columns = 5;

  /// Tile height over width: circle, gap and two short lines of label.
  static const double tileAspect = 0.72;

  final List<Category> categories;
  final String? selectedId;
  final String addLabel;
  final ValueChanged<Category> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.h12,
        crossAxisSpacing: AppSpacing.w4,
        childAspectRatio: tileAspect,
        children: <Widget>[
          for (final Category category in categories)
            _Tile(
              label: category.name,
              selected: category.id == selectedId,
              onTap: () {
                AppMotion.selection();
                onSelected(category);
              },
              badge: CategoryBadge(iconKey: category.iconKey, selected: category.id == selectedId),
            ),
          _Tile(label: addLabel, selected: false, onTap: onAdd, badge: const _AddBadge()),
        ],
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
