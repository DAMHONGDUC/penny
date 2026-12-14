import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// A row of choices that scrolls sideways inside a card, so a pick never leaves the screen for a sheet.
class ChipStrip extends StatelessWidget {
  const ChipStrip({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(AppSpacing.w16, 0, AppSpacing.w16, AppSpacing.h12),
      child: Row(
        children: <Widget>[
          for (final (int index, Widget child) in children.indexed) ...<Widget>[
            if (index > 0) SizedBox(width: AppSpacing.w8),
            child,
          ],
        ],
      ),
    );
  }
}
