import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_primitives.dart';

/// The value at the end of a form row and the chevron saying a tap opens its sheet; the look of Chi tiết.
class RowValue extends StatelessWidget {
  const RowValue(this.text, {super.key, this.placeholder = false, this.icon});

  final String text;

  /// Drawn before the text, such as the wallet's icon.
  final IconData? icon;

  /// Nothing chosen yet: the text is a muted hint.
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[AppIcon(icon!, size: AppIconSize.small, color: palette.primary), SizedBox(width: AppSpacing.w8)],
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
