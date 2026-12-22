import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';

/// A titled explanation in a bottom sheet.
typedef AppExplainSheet = SDExplainSheet;

/// The info icon beside a title: a section's explanation lives behind it, never as a paragraph on the screen.
class AppInfoButton extends StatelessWidget {
  const AppInfoButton({super.key, required this.title, required this.message});

  /// The sheet's title, in sentence case (the section's name).
  final String title;

  /// The explanation the sheet shows.
  final String message;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return SDInfoButton(title: title, message: message, tooltip: l10n.infoButtonLabel, closeLabel: l10n.commonClose);
  }
}
