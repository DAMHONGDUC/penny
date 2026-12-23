import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';

export 'package:system_design/system_design.dart' show SDConfirmDialogPresenter, SDNoticePresenter;

// Notices, the yes / no dialog, the loading overlay and the keyboard dismisser need nothing from the app.
typedef AppNoticeKind = SDNoticeKind;
typedef AppNotice = SDNotice;
typedef AppConfirmDialog = SDConfirmDialog;
typedef AppLoadingOverlay = SDLoadingOverlay;
typedef KeyboardDismiss = SDKeyboardDismiss;

/// The kit's bottom sheet with the app's word for its close button.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child});

  static const double maxHeightFactor = SDSheet.maxHeightFactor;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SDSheet(closeLabel: AppLocalizations.of(context).commonClose, child: child);
  }
}

extension AppSheetPresenter on AppSheet {
  Future<T?> show<T>(BuildContext context) => showSDSheet<T>(context, sheet: this);
}
