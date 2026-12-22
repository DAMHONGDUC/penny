import 'package:material_ui/material_ui.dart';

import '../router/glass_tab_bar.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import 'app_primitives.dart';

/// The round action floating at a screen's bottom right, above the tab bar if there is one; the bar's scan button look.
/// A hairline instead of a shadow: nothing hovers (owner's rule).
class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// From the screen's bottom edge to the button's: past the home indicator and, on a tab, the bar, then a small gap.
  static double bottom(BuildContext context, {bool overBar = true}) =>
      MediaQueryData.fromView(View.of(context)).viewPadding.bottom + (overBar ? AppSpacing.navHeight : 0) + AppSpacing.h12;

  /// What a list under the button leaves at its end, so its last row scrolls clear of it.
  static double clearance(BuildContext context, {bool overBar = true}) => bottom(context, overBar: overBar) + AppSpacing.navAddButton + AppSpacing.h24;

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

/// A screen's body with its add button floating over it: the one place an add button sits (owner's rule).
/// The body runs to the screen's bottom edge and leaves [AppFloatingButton.clearance] at its end.
class AppFloatingAdd extends StatelessWidget {
  const AppFloatingAdd({super.key, required this.label, required this.onAdd, required this.child, this.overBar = false});

  /// What the plus adds, read out by a screen reader.
  final String label;

  /// Null leaves the button out.
  final VoidCallback? onAdd;

  /// On a tab the button sits above the tab bar.
  final bool overBar;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: <Widget>[
      Positioned.fill(child: child),
      if (onAdd case final VoidCallback add)
        Positioned(
          right: AppSpacing.gutter,
          bottom: AppFloatingButton.bottom(context, overBar: overBar),
          child: AppFloatingButton(icon: AppIcons.add, label: label, onTap: add),
        ),
    ],
  );
}
