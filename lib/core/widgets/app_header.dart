import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_primitives.dart';

/// Top of a pushed screen: the kit's bar, with the app's words for its button and the router to leave by.
class AppHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHeaderBar({super.key, required this.title, this.tag, this.large = false, this.close = false, this.actions = const <Widget>[]});

  final String title;

  /// Stands in the title's place, such as a pill; [title] is then only read out.
  final Widget? tag;

  /// A 20-size title next to the button; otherwise a small title is centred.
  final bool large;

  /// A cross instead of a back arrow, for screens opened as a sheet or dialog.
  final bool close;
  final List<Widget> actions;

  @override
  Size get preferredSize => Size.fromHeight(SDSpacingConstant.h56 + SDSpacingConstant.h12);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (context.android) return _AndroidBar(title: title, tag: tag, close: close, actions: actions);
    final Widget bar = SDHeaderBar(
      title: tag == null ? title : '',
      large: large,
      close: close,
      actions: actions,
      leadingLabel: close ? l10n.commonClose : l10n.commonBack,
      onLeading: () => context.pop(),
    );

    return switch (tag) {
      final Widget pill => Stack(
        children: <Widget>[
          bar,
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(top: SDSpacingConstant.h12),
                child: Center(
                  child: Semantics(label: title, header: true, excludeSemantics: true, child: pill),
                ),
              ),
            ),
          ),
        ],
      ),
      null => bar,
    };
  }
}

/// Android's top bar: a plain arrow at the edge, the title right after it, the actions at the end.
class _AndroidBar extends StatelessWidget {
  const _AndroidBar({required this.title, required this.tag, required this.close, required this.actions});

  final String title;
  final Widget? tag;
  final bool close;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget heading = switch (tag) {
      final Widget pill => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(label: title, header: true, excludeSemantics: true, child: pill),
      ),
      null => Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.title(context.palette)),
    };

    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: SDSpacingConstant.h56,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
          child: Row(
            children: <Widget>[
              AppRoundButton(
                icon: close ? AppIcons.close : AppIcons.backFor(context),
                label: close ? l10n.commonClose : l10n.commonBack,
                onTap: () => context.pop(),
              ),
              SizedBox(width: AppSpacing.w4),
              Expanded(child: heading),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
