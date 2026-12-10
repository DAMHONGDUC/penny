import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/widgets/app_primitives.dart';

/// Round category icon in its own tone; [selected] fills it with the primary colour and adds a ring.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.iconKey, this.selected = false, this.color});

  final String iconKey;
  final bool selected;

  /// Background when not selected, e.g. a chart colour in the legend.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final CategoryTone tone = palette.toneFor(iconKey);

    return Container(
      width: AppSpacing.categoryCircle,
      height: AppSpacing.categoryCircle,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? palette.primary : (color ?? tone.fill),
        border: Border.all(color: selected ? palette.accentSoft : Colors.transparent, width: 3),
      ),
      child: Center(child: AppIcon(AppIcons.forCategory(iconKey), color: selected ? palette.onPrimary : (color == null ? tone.icon : palette.ink))),
    );
  }
}
