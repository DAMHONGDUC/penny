import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_primitives.dart';

/// Round category icon drawn in its own colour; [selected] fills it with the primary colour and adds a ring.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.iconKey, this.tone, this.selected = false, this.color});

  final String iconKey;

  /// The category's picked colour; null follows [iconKey].
  final int? tone;
  final bool selected;

  /// Background when not selected, e.g. a chart colour in the legend.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Container(
      width: AppSpacing.categoryCircle,
      height: AppSpacing.categoryCircle,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? palette.primary : (color ?? palette.chip),
        border: Border.all(color: selected ? palette.accentSoft : Colors.transparent, width: 3),
      ),
      child: Center(child: AppIcon(AppIcons.forCategory(iconKey), color: selected ? palette.onPrimary : (color == null ? palette.categoryColor(iconKey, tone: tone) : palette.ink))),
    );
  }
}
