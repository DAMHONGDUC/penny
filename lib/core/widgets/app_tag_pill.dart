import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// A short highlighted tag beside a value (suggested, default), in the accent tint.
class AppTagPill extends StatelessWidget {
  const AppTagPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(color: palette.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8, vertical: AppSpacing.h2),
        child: Text(label, maxLines: 1, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
      ),
    );
  }
}
