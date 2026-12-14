import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'app_primitives.dart';

/// An icon in a soft primary circle: the lead of a row or panel, or the one icon a page is about.
class AppRoundIcon extends StatelessWidget {
  const AppRoundIcon(this.icon, {super.key, this.size = AppIconSize.small});

  final IconData icon;
  final AppIconSize size;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final double side = size == AppIconSize.hero ? AppSpacing.donutSize / 2 : AppSpacing.rowIcon;

    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(color: palette.accentSoft, shape: BoxShape.circle),
      child: Center(child: AppIcon(icon, size: size, color: palette.primary)),
    );
  }
}
