import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_primitives.dart';

/// Top of a pushed screen, as in the designs: a round back or close button, then the title.
/// [large] puts a 20-size title next to the button (12, 14); otherwise a small title is centred (04, 19, 20).
class AppHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHeaderBar({super.key, required this.title, this.large = false, this.close = false, this.actions = const <Widget>[]});

  final String title;
  final bool large;

  /// A cross instead of a back arrow, for screens opened as a sheet or dialog.
  final bool close;
  final List<Widget> actions;

  @override
  Size get preferredSize => Size.fromHeight(AppSpacing.h56 + AppSpacing.h12);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget button = AppRoundButton(
      icon: close ? AppIcons.close : AppIcons.back,
      label: close ? l10n.commonClose : l10n.commonBack,
      onTap: () => context.pop(),
    );
    final Text heading = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: large ? TextAlign.start : TextAlign.center,
      style: large ? AppTypography.title(palette) : AppTypography.bodyStrong(palette),
    );

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.w16, AppSpacing.h12, AppSpacing.w16, 0),
        child: SizedBox(
          height: AppSpacing.h56,
          child: Row(
            children: <Widget>[
              button,
              SizedBox(width: AppSpacing.w8),
              Expanded(child: heading),
              SizedBox(width: AppSpacing.w8),
              // A centred title stays centred: the end gets at least the button's width.
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: large ? 0 : AppSpacing.touchTarget),
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
