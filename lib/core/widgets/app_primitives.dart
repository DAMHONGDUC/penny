import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Icon at a size from [AppIconSize]; never a raw `Icon` in feature code.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = AppIconSize.medium, this.color, this.semanticLabel});

  final IconData icon;
  final AppIconSize size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(icon, size: size.value.r, color: color ?? context.palette.ink, semanticLabel: semanticLabel);
}

/// Surface + radius + soft shadow. No padding and no margin: the content and the parent own those.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.onTap});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.r24);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: radius,
        boxShadow: <BoxShadow>[BoxShadow(color: palette.shadow, blurRadius: AppSpacing.r24, offset: Offset(0, AppSpacing.h8))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(borderRadius: radius, onTap: onTap, child: child),
      ),
    );
  }
}

/// A hairline that takes exactly the space it draws; placed between items only.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: 1, child: ColoredBox(color: context.palette.line));
}

/// A form error: an icon and red text, so colour is not the only signal.
class AppErrorLine extends StatelessWidget {
  const AppErrorLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      children: <Widget>[
        AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger),
        SizedBox(width: AppSpacing.w4),
        Text(text, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
      ],
    );
  }
}
