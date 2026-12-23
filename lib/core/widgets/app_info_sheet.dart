import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import 'app_presenters.dart';
import 'app_primitives.dart';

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

/// The same explanation from a screen's top bar, drawn as the round buttons it sits beside.
class AppInfoRoundButton extends StatelessWidget {
  const AppInfoRoundButton({super.key, required this.title, required this.message});

  /// The sheet's title, in sentence case (the screen's name).
  final String title;

  /// The explanation the sheet shows.
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppRoundButton(
      icon: AppIcons.info,
      label: AppLocalizations.of(context).infoButtonLabel,
      onTap: () => AppSheet(child: AppExplainSheet(title: title, message: message)).show<void>(context),
    );
  }
}
