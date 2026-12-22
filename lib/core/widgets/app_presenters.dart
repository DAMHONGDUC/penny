import 'package:material_ui/material_ui.dart';
import 'package:system_design_v6/v6.dart';

import '../../l10n/app_localizations.dart';

export 'package:system_design_v6/v6.dart' show SdConfirmDialogPresenterV6, SdNoticePresenterV6;

// Notices, the yes / no dialog and the keyboard dismisser need nothing from the app.
typedef AppNoticeKind = SdNoticeKindV6;
typedef AppNotice = SdNoticeV6;
typedef AppConfirmDialog = SdConfirmDialogV6;
typedef KeyboardDismiss = SdKeyboardDismissV6;

/// The kit's bottom sheet with the app's word for its close button.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child});

  static const double maxHeightFactor = SdSheetV6.maxHeightFactor;

  final Widget child;

  @override
  Widget build(BuildContext context) => SdSheetV6(closeLabel: AppLocalizations.of(context).commonClose, child: child);
}

extension AppSheetPresenter on AppSheet {
  Future<T?> show<T>(BuildContext context) => showSdSheetV6<T>(context, sheet: this);
}
