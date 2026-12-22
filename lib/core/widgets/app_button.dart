import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_glass.dart';
import 'app_primitives.dart';

/// Owner's rule: the main action is filled, a side action is outlined, a delete is filled red.
enum AppButtonVariant { primary, secondary, danger }

/// The one labelled button; the look is the [variant], size and padding are the same for all.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.variant = AppButtonVariant.primary, this.icon, this.logo});

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// An SVG asset in place of [icon], for a button that names another company. `currentColor` in it is the label's colour.
  final String? logo;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool enabled = onPressed != null;
    // Fill (null: none), label colour, outline (null: none).
    final (Color? fill, Color foreground, Color? outline) = switch (variant) {
      AppButtonVariant.primary => (palette.primary, palette.onPrimary, null),
      AppButtonVariant.secondary => (null, palette.primary, palette.primary),
      // A delete is outlined in red, never filled: it reads as a warning without taking over the row.
      AppButtonVariant.danger => (null, palette.danger, palette.danger),
    };
    final StadiumBorder shape = StadiumBorder(side: outline == null ? BorderSide.none : BorderSide(color: outline, width: AppSpacing.stroke));
    // Liquid Glass: the button becomes glass, a filled one tinted with its colour.
    final bool glass = context.look.glass;
    final Widget button = Material(
      color: glass ? Colors.transparent : (fill ?? Colors.transparent),
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onPressed,
        child: SizedBox(
          height: AppSpacing.buttonHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon case final IconData glyph) ...<Widget>[AppIcon(glyph, color: foreground), SizedBox(width: AppSpacing.w8)],
                if (logo case final String asset) ...<Widget>[
                  SvgPicture.asset(asset, width: AppIconSize.medium.value.r, height: AppIconSize.medium.value.r, theme: SvgTheme(currentColor: foreground)),
                  SizedBox(width: AppSpacing.w8),
                ],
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
      child: glass ? AppGlass(borderRadius: BorderRadius.circular(AppSpacing.rPill), tint: fill, shine: false, child: button) : button,
    );
  }
}
