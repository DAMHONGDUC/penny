import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import '../../l10n/app_localizations.dart';
import 'app_button.dart';
import 'app_glass.dart';
import 'app_primitives.dart';

enum AppNoticeKind { success, error }

/// A short message drawn into the root overlay, so it shows above sheets too.
/// The kind picks a different icon, so colour is never the only signal.
class AppNotice extends StatelessWidget {
  const AppNotice({super.key, required this.message, this.kind = AppNoticeKind.success});

  static const Duration visibleFor = Duration(seconds: 3);

  final String message;
  final AppNoticeKind kind;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool isError = kind == AppNoticeKind.error;
    final Widget body = Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(isError ? AppIcons.warning : AppIcons.check, color: isError ? palette.danger : palette.income),
          SizedBox(width: AppSpacing.w8),
          Flexible(child: Text(message, style: AppTypography.bodyStrong(palette))),
        ],
      ),
    );

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
          child: context.look.glass ? AppGlass(borderRadius: BorderRadius.circular(AppSpacing.r24), child: body) : AppCard(child: body),
        ),
      ),
    );
  }
}

extension AppNoticePresenter on AppNotice {
  void show(BuildContext context) {
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext _) => Material(type: MaterialType.transparency, child: this),
    );

    overlay.insert(entry);
    Timer(AppNotice.visibleFor, entry.remove);
  }
}

/// Yes / no question before something that cannot be undone.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({super.key, required this.title, required this.body, required this.confirmLabel, required this.cancelLabel});

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.r24)),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: AppTypography.title(palette)),
            SizedBox(height: AppSpacing.h8),
            Text(body, style: AppTypography.body(palette).copyWith(color: palette.muted)),
            SizedBox(height: AppSpacing.h24),
            AppButton(label: confirmLabel, variant: AppButtonVariant.danger, onPressed: () => Navigator.of(context).pop(true)),
            SizedBox(height: AppSpacing.actionGap),
            AppButton(label: cancelLabel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop(false)),
          ],
        ),
      ),
    );
  }
}

extension AppConfirmDialogPresenter on AppConfirmDialog {
  Future<bool> show(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(context: context, useRootNavigator: true, builder: (BuildContext _) => this);

    return confirmed ?? false;
  }
}

/// Bottom sheet container: rounded top, keyboard-aware, on the root navigator.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child});

  /// The most of the screen's height a sheet may take (owner's rule); a taller body scrolls inside its own sheet.
  static const double maxHeightFactor = 0.8;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    // The top bar of every sheet: a grabber over the content, and a close button at the right level with the sheet's title.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor),
        child: SafeArea(
          top: false,
          child: Stack(
            children: <Widget>[
              Padding(padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h24, AppSpacing.gutter, AppSpacing.bottomGap(context)), child: child),
              Positioned(
                top: AppSpacing.h8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: AppSpacing.sheetGrabberWidth,
                    height: AppSpacing.h4,
                    decoration: BoxDecoration(color: palette.line, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.h12,
                right: AppSpacing.w8,
                child: IconButton(
                  tooltip: AppLocalizations.of(context).commonClose,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: AppIcon(AppIcons.close, color: palette.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension AppSheetPresenter on AppSheet {
  /// Every sheet the same in both looks: the full screen width, rounded top corners, solid in the card colour (no glass, no gradient).
  /// The field being typed in loses focus first, so closing the sheet never hands it the keyboard back.
  Future<T?> show<T>(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();

    return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: context.palette.surface,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: double.infinity),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.r24))),
    sheetAnimationStyle: AnimationStyle(duration: AppMotion.of(context, AppMotion.base)),
    builder: (BuildContext sheet) => this,
  );
  }
}

/// A tap on nothing closes the keyboard; wraps the whole app once.
class KeyboardDismiss extends StatelessWidget {
  const KeyboardDismiss({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => FocusManager.instance.primaryFocus?.unfocus(), child: child);
}
