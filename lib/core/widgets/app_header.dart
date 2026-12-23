import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';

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
