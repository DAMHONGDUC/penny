import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';
import '../logging/app_logger.dart';
import '../platform/app_sound.dart';

export 'package:system_design/system_design.dart' show SDConfirmDialogPresenter;

// Notices, the yes / no dialog, the loading overlay and the keyboard dismisser need nothing from the app.
typedef AppNoticeKind = SDNoticeKind;
typedef AppNotice = SDNotice;
typedef AppConfirmDialog = SDConfirmDialog;
typedef AppLoadingOverlay = SDLoadingOverlay;
typedef KeyboardDismiss = SDKeyboardDismiss;

extension AppNoticePresenter on AppNotice {
  /// The one way to show a notice: with its sound, and an error is reported before the user sees it.
  void show(BuildContext context) {
    if (kind == AppNoticeKind.error) AppLogger.errorNotice();
    sound.play(ProviderScope.containerOf(context, listen: false).read(noticeSoundProvider));
    SDNoticePresenter(this).show(context);
  }

  AppSound get sound {
    return switch (kind) {
      AppNoticeKind.success => AppSound.success,
      AppNoticeKind.error => AppSound.error,
      AppNoticeKind.info => AppSound.info,
    };
  }
}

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
