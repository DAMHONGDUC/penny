import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_glass.dart';
import 'app_primitives.dart';

enum AppButtonVariant { primary, secondary, text, danger }

/// The one labelled button; the look is the [variant], padding is the same for all.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.variant = AppButtonVariant.primary, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool enabled = onPressed != null;
    final (Color background, Color foreground) = switch (variant) {
      AppButtonVariant.primary => (palette.primary, palette.onPrimary),
      AppButtonVariant.secondary => (palette.chip, palette.ink),
      AppButtonVariant.text => (Colors.transparent, palette.ink),
      AppButtonVariant.danger => (Colors.transparent, palette.danger),
    };
    final bool filled = variant == AppButtonVariant.primary || variant == AppButtonVariant.secondary;
    final double height = filled ? AppSpacing.buttonHeight : AppSpacing.touchTarget;
    // Liquid Glass: the filled buttons become glass, the primary one tinted with the brand colour.
    final bool glass = filled && context.look.glass;
    final Widget button = Material(
        color: glass ? Colors.transparent : background,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) AppIcon(icon!, color: foreground),
                  if (icon != null) SizedBox(width: AppSpacing.w8),
                  // Long labels and large text sizes shorten the label instead of overflowing the pill.
                  Flexible(
                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette).copyWith(color: foreground)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: glass
          ? AppGlass(
              borderRadius: BorderRadius.circular(AppSpacing.rPill),
              tint: variant == AppButtonVariant.primary ? palette.primary : null,
              child: button,
            )
          : button,
    );
  }
}
