import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'app_primitives.dart';

/// Where an empty state sits, which sets its look.
enum AppEmptyKind {
  /// The whole body is empty: centred in the space left, icon above the text.
  page,

  /// One part of a scrolling screen is empty (a list under a header): icon above the text, with room above and below.
  section,

  /// Inside a card, in place of its rows: one muted line at the start, no icon.
  inline,
}

/// The one "nothing here" UI: every empty list, search or chart uses it and picks a [kind].
/// [title] is the line read first; [body] explains or tells what to do; [action] is a button that fixes it (clear a filter).
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({super.key, required this.title, this.body, this.icon, this.kind = AppEmptyKind.section, this.actionLabel, this.onAction});

  final String title;
  final String? body;
  final IconData? icon;
  final AppEmptyKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    if (kind == AppEmptyKind.inline) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20, vertical: AppSpacing.h16),
        child: Text(title, style: AppTypography.caption(palette)),
      );
    }

    final Widget content = Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon case final IconData glyph) ...<Widget>[
            AppIcon(glyph, size: AppIconSize.large, color: palette.primary),
            SizedBox(height: AppSpacing.h12),
          ],
          Text(title, textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette)),
          if (body case final String text) ...<Widget>[
            SizedBox(height: AppSpacing.h4),
            Text(text, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
          ],
          if (actionLabel case final String label) ...<Widget>[
            SizedBox(height: AppSpacing.h16),
            AppButton(label: label, variant: AppButtonVariant.secondary, onPressed: onAction),
          ],
        ],
      ),
    );

    return kind == AppEmptyKind.page ? Center(child: SingleChildScrollView(child: content)) : SizedBox(width: double.infinity, child: content);
  }
}
