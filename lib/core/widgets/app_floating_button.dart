import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import 'app_primitives.dart';

/// The floating plus: the kit's round one, or on Android Material's rounded square. No shadow on either (owner's rule).
class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// From the screen's bottom edge to the button's.
  static double bottom(BuildContext context, {bool overBar = true}) {
    if (!context.android) return SDFloatingButton.bottom(context, overBar: overBar);

    return MediaQueryData.fromView(View.of(context)).viewPadding.bottom + (overBar ? AppSpacing.androidNavHeight : 0) + AppSpacing.h16;
  }

  /// What a list under the button leaves at its end, so its last row scrolls clear of it.
  static double clearance(BuildContext context, {bool overBar = true}) {
    if (!context.android) return SDFloatingButton.clearance(context, overBar: overBar);

    return bottom(context, overBar: overBar) + AppSpacing.androidAddButton + AppSpacing.h24;
  }

  @override
  Widget build(BuildContext context) {
    if (!context.android) return SDFloatingButton(icon: icon, label: label, onTap: onTap);
    final AppPalette palette = context.palette;
    final BorderRadius corner = BorderRadius.circular(AppSpacing.androidAddCorner);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: palette.primary,
        borderRadius: corner,
        child: InkWell(
          onTap: onTap,
          borderRadius: corner,
          child: SizedBox.square(
            dimension: AppSpacing.androidAddButton,
            child: Center(child: AppIcon(icon, color: palette.onPrimary)),
          ),
        ),
      ),
    );
  }
}

/// A screen's body with its add button floating over it: the one place an add button sits (owner's rule).
class AppFloatingAdd extends StatelessWidget {
  const AppFloatingAdd({super.key, required this.label, required this.onAdd, required this.child, this.overBar = false});

  final String label;

  /// Null leaves the button out.
  final VoidCallback? onAdd;

  /// On a tab the button sits above the tab bar.
  final bool overBar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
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
}
