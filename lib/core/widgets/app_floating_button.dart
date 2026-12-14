import 'package:material_ui/material_ui.dart';

import '../router/glass_tab_bar.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import 'app_primitives.dart';

/// The round action floating over a tab, just above the bar at its right; the bar's own scan button look, glass or plain.
/// A hairline instead of a shadow: nothing hovers (owner's rule).
class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// From the screen's bottom edge to the button's: past the home indicator and the bar, then a small gap.
  static double bottom(BuildContext context) => MediaQueryData.fromView(View.of(context)).viewPadding.bottom + AppSpacing.navHeight + AppSpacing.h12;

  /// What a list under the button leaves at its end, so its last row scrolls clear of it.
  static double clearance(BuildContext context) => AppSpacing.navClearance(context) + AppSpacing.navAddButton + AppSpacing.h12;

  @override
  Widget build(BuildContext context) {
    if (context.look.glass) return GlassActionButton(icon: icon, label: label, onTap: onTap);
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSpacing.navAddButton,
          height: AppSpacing.navAddButton,
          decoration: BoxDecoration(
            color: palette.primary,
            shape: BoxShape.circle,
            border: Border.all(color: palette.line, width: AppSpacing.hairline),
          ),
          child: Center(child: AppIcon(icon, color: palette.onPrimary)),
        ),
      ),
    );
  }
}
