import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_presenters.dart';
import 'app_primitives.dart';

/// The info icon beside a title: a section's explanation lives behind it, in an [AppExplainSheet], never as a paragraph on the screen.
class AppInfoButton extends StatelessWidget {
  const AppInfoButton({super.key, required this.title, required this.message});

  /// The sheet's title, in sentence case (the section's name, not its small-caps header).
  final String title;

  /// The explanation the sheet shows.
  final String message;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).infoButtonLabel,
    visualDensity: VisualDensity.compact,
    onPressed: () => AppSheet(child: AppExplainSheet(title: title, message: message)).show<void>(context),
    icon: AppIcon(AppIcons.info, size: AppIconSize.medium, color: context.palette.muted),
  );
}

/// A titled explanation in a bottom sheet; a long one scrolls inside the sheet's 80% height.
class AppExplainSheet extends StatelessWidget {
  const AppExplainSheet({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Clear of the sheet's close button at the right.
        Padding(
          padding: EdgeInsets.only(right: AppSpacing.w24 + AppSpacing.w16),
          child: Text(title, style: AppTypography.title(palette)),
        ),
        SizedBox(height: AppSpacing.h12),
        Flexible(child: SingleChildScrollView(child: Text(message, style: AppTypography.body(palette)))),
        SizedBox(height: AppSpacing.h8),
      ],
    );
  }
}
