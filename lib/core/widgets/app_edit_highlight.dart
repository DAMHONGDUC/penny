import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_palette.dart';

/// A typed field (an amount card, a text line in a card): a tap anywhere on [child] starts the edit with the cursor
/// at the end, and the whole area tints while [focusNode] has focus, so the user sees what is being edited.
class AppEditHighlight extends StatelessWidget {
  const AppEditHighlight({super.key, required this.focusNode, required this.controller, required this.child, this.tone});

  final FocusNode focusNode;
  final TextEditingController controller;
  final Widget child;

  /// An amount's colour: while typed the area deepens in it rather than in the neutral shade.
  final Color? tone;

  void _edit() {
    focusNode.requestFocus();
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return ListenableBuilder(
      listenable: focusNode,
      builder: (BuildContext context, Widget? field) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _edit,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          // A neutral shade one step off the card's surface marks a text field; an amount deepens in its own colour.
          color: switch (tone) {
            final Color amount => amount.withValues(alpha: focusNode.hasFocus ? AppPalette.amountFocusOpacity : 0),
            null => focusNode.hasFocus ? palette.chip : palette.chip.withValues(alpha: 0),
          },
          child: field,
        ),
      ),
      child: child,
    );
  }
}
