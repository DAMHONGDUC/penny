import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';

/// A sliver that keeps [child], a list's switch, on top while the rows scroll under it.
/// A hairline shows under it once something is under it.
class AppPinnedSwitch extends StatelessWidget {
  const AppPinnedSwitch({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return SliverLayoutBuilder(
      builder: (BuildContext _, SliverConstraints scroll) => PinnedHeaderSliver(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.background,
            border: Border(bottom: BorderSide(color: scroll.scrollOffset > 0 ? palette.line : palette.background, width: AppSpacing.hairline)),
          ),
          child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8), child: child),
        ),
      ),
    );
  }
}
