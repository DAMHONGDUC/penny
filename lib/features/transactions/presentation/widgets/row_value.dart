import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_primitives.dart';

/// The value at the end of a form row and the chevron saying a tap opens its sheet; the look of the detail screen.
class RowValue extends StatelessWidget {
  const RowValue(this.text, {super.key, this.placeholder = false, this.icon, this.iconColor, this.leading});

  final String text;

  /// Drawn before the text, such as a category's icon.
  final IconData? icon;

  /// The icon's colour: a category's own, so it matches the category grid; null is the brand colour.
  final Color? iconColor;

  /// A widget before the text in place of [icon], such as a wallet's brand mark.
  final Widget? leading;

  /// Nothing chosen yet: the text is a muted hint.
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (leading case final Widget mark) ...<Widget>[mark, SizedBox(width: AppSpacing.w8)]
        else if (icon case final IconData glyph) ...<Widget>[AppIcon(glyph, size: AppIconSize.small, color: iconColor ?? palette.primary), SizedBox(width: AppSpacing.w8)],
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
          child: Text(
            text,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: placeholder ? AppTypography.body(palette).copyWith(color: palette.muted) : AppTypography.bodyStrong(palette),
          ),
        ),
        SizedBox(width: AppSpacing.w4),
        AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
      ],
    );
  }
}
