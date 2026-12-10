import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// One month or year in a picker grid: a filled chip, primary when picked, faint when out of reach.
class MonthCell extends StatelessWidget {
  const MonthCell({super.key, required this.label, required this.selected, required this.enabled, required this.onTap});

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color ink = selected ? palette.onPrimary : (enabled ? palette.ink : palette.faint);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? palette.primary : palette.chip,
        borderRadius: BorderRadius.circular(AppSpacing.r12),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.r12),
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
            child: Center(
              child: Text(label, style: (selected ? AppTypography.bodyStrong(palette) : AppTypography.body(palette)).copyWith(color: ink)),
            ),
          ),
        ),
      ),
    );
  }
}
