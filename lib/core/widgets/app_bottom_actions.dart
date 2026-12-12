import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Bottom actions: a screen's buttons pinned under its scrolling body, never inside it (owner's rule).
/// It ends [AppSpacing.bottomEdge] above the safe area, [AppSpacing.keyboardGap] above an open keyboard. Buttons in a row share the width; rows and buttons sit [AppSpacing.actionGap] apart.
/// Use as the last child of a `Column` whose body is `Expanded`, so it rises with the keyboard.
class AppBottomActions extends StatelessWidget {
  const AppBottomActions({super.key, required this.actions, this.above = const <Widget>[], this.footer, this.inset = true});

  /// The main row, primary action last.
  final List<Widget> actions;

  /// An optional row over the main one, for a second group of actions.
  final List<Widget> above;

  /// A caption under the buttons, such as where an exported file can go.
  final String? footer;

  /// Off inside a sheet, which already pads its sides and bottom.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final String? note = footer;

    return SafeArea(
      top: false,
      child: Padding(
        padding: inset ? EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.bottomGap(context)) : EdgeInsets.only(top: AppSpacing.h16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (above.isNotEmpty) ...<Widget>[_ActionRow(children: above), SizedBox(height: AppSpacing.actionGap)],
            _ActionRow(children: actions),
            if (note != null) ...<Widget>[
              SizedBox(height: AppSpacing.h8),
              Text(note, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
        children: <Widget>[
          for (final (int index, Widget child) in children.indexed) ...<Widget>[
            if (index > 0) SizedBox(width: AppSpacing.actionGap),
            Expanded(child: child),
          ],
        ],
      );
}
