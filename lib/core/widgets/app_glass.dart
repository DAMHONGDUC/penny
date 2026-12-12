import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';

/// A Liquid Glass surface (iOS 26+): what lies behind blurs and turns more vivid through a light tint,
/// with an edge that catches the light top-left. [tint] replaces the plain tint, e.g. for a prominent button.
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
          filter: ImageFilter.compose(
            outer: ColorFilter.matrix(AppLook.saturate(AppLook.glassVibrancy)),
            inner: ImageFilter.blur(sigmaX: AppLook.glassBlur, sigmaY: AppLook.glassBlur),
          ),
          child: CustomPaint(
            foregroundPainter: _GlassEdge(radius: borderRadius, light: palette.glassEdge, width: AppSpacing.h2 / 2),
            child: DecoratedBox(
              decoration: BoxDecoration(color: tint ?? palette.glassTint, borderRadius: borderRadius),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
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
      ),
    );
  }
}

/// The rim: bright where the light comes from (top-left), fading to a faint line bottom-right.
class _GlassEdge extends CustomPainter {
  const _GlassEdge({required this.radius, required this.light, required this.width});

  final BorderRadius radius;
  final Color light;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final Paint rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[light, light.withValues(alpha: light.a * AppLook.glassRimFade), light],
        stops: const <double>[0, 0.6, 1],
      ).createShader(bounds);

    canvas.drawRRect(radius.toRRect(bounds).deflate(width / 2), rim);
  }

  @override
  bool shouldRepaint(_GlassEdge old) => old.radius != radius || old.light != light || old.width != width;
}
