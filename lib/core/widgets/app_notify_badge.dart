import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';

/// A row's leading icon with a small bell in its corner: notifications on or off, read out in the app's words.
class AppNotifyBadge extends StatelessWidget {
  const AppNotifyBadge({super.key, required this.on, required this.child});

  final bool on;

  /// The leading icon: a category circle, the budget ring.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return SDNotifyBadge(on: on, label: on ? l10n.notifyOn : l10n.notifyOff, child: child);
  }
}
