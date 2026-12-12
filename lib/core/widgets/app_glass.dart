import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';

/// A Liquid Glass surface (iOS 26+): what lies behind blurs through a light tint, with a bright edge
/// and a shine from the top-left. [tint] replaces the plain glass tint, e.g. for a prominent button.
class AppGlass extends StatelessWidget {
  const AppGlass({super.key, required this.borderRadius, required this.child, this.tint, this.shadow = true});

  final BorderRadius borderRadius;
  final Widget child;
  final Color? tint;

  /// Off where the surface sits flush, such as a sheet's edge.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadow ? <BoxShadow>[BoxShadow(color: palette.floatShadow, blurRadius: AppSpacing.r24, offset: Offset(0, AppSpacing.h8))] : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: AppLook.glassBlur, sigmaY: AppLook.glassBlur),
          child: DecoratedBox(
            decoration: BoxDecoration(color: tint ?? palette.glassTint, borderRadius: borderRadius),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(color: palette.glassEdge, width: AppSpacing.h2 / 2),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.center,
                  colors: <Color>[palette.glassShine, palette.glassShine.withValues(alpha: 0)],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
