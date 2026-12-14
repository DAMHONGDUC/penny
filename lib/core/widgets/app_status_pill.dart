import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_primitives.dart';

/// What a status says, which sets its colour and icon (the icon says it too, not the colour alone).
enum AppStatusKind {
  /// Done: paid, received, ready.
  success,

  /// Needs the user now: overdue, failed.
  danger,

  /// Not done yet, nothing wrong: unpaid before its due date.
  neutral,
}

/// One status ("Paid this period", "Overdue 05/01") as a small tinted pill with its icon.
class AppStatusPill extends StatelessWidget {
  const AppStatusPill({super.key, required this.label, required this.kind});

  final String label;
  final AppStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final (Color colour, Color fill, IconData icon) = switch (kind) {
      AppStatusKind.success => (palette.income, palette.incomeSoft, AppIcons.check),
      AppStatusKind.danger => (palette.danger, palette.danger.withValues(alpha: AppPalette.washOpacity), AppIcons.warning),
      AppStatusKind.neutral => (palette.muted, palette.chip, AppIcons.pending),
    };

    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8, vertical: AppSpacing.h2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(icon, size: AppIconSize.small, color: colour),
            SizedBox(width: AppSpacing.w4),
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.captionStrong(palette).copyWith(color: colour))),
          ],
        ),
      ),
    );
  }
}
