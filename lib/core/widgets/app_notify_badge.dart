import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'app_primitives.dart';

/// A row's leading icon wearing a small bell in its bottom-right corner: notifications on (primary bell) or off
/// (muted, struck bell). The same corner a paid transaction wears its verified mark, so the info line stays text only.
/// Read out as words, so the state never rests on colour alone.
class AppNotifyBadge extends StatelessWidget {
  const AppNotifyBadge({super.key, required this.on, required this.child});

  final bool on;

  /// The leading icon: a category circle, the budget ring.
  final Widget child;

  /// How far the bell hangs past the icon's edge.
  static double get overhang => AppSpacing.w4;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        Positioned(
          right: -overhang,
          bottom: -overhang,
          // A ring of the card colour cuts the bell out of the icon under it.
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: palette.surface),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.h2 / 2),
              child: AppIcon(
                on ? AppIcons.bellOn : AppIcons.bellOff,
                size: AppIconSize.small,
                color: on ? palette.primary : palette.muted,
                semanticLabel: on ? l10n.notifyOn : l10n.notifyOff,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
