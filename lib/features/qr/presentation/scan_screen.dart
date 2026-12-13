import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../../fixed_bills/presentation/fixed_bill_tile.dart';
import '../../fixed_bills/providers.dart';
import '../domain/payment_qr.dart';
import '../providers.dart';
import 'scan_frame.dart';
import 'scan_overlay.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// Scan (04 entry): the camera, "From photo", and the fixed bills one tap away.
/// In pick mode it returns the payload to the caller instead of opening the confirm screen.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.pick = false});

  final bool pick;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  /// Mock scan (Settings, debug builds): no camera at all, the sample code lands instead. Read once: the screen is short-lived.
  late final bool _mocking = ref.read(mockScanProvider);

  /// Made on first use, so a mock scan never starts the camera (the simulator has none).
  MobileScannerController? _controller;
  MobileScannerController get _camera => _controller ??= MobileScannerController(formats: const <BarcodeFormat>[BarcodeFormat.qrCode]);

  /// One code at a time: the camera keeps reporting the same code while it is in view.
  bool _handling = false;

  @override
  void initState() {
    super.initState();
    if (_mocking) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) => _mock());
    } else {
      // The scanner asks for the camera itself; once it was refused, show how to turn it back on.
      WidgetsBinding.instance.addPostFrameCallback((Duration _) => PermissionGuard.guideIfDenied(context, ref, AppPermission.camera));
    }
  }

  Future<void> _mock() async {
    await Future<void>.delayed(mockDelay);
    if (mounted) await _handle(MockScan.payload);
  }

  /// Long enough to see the scan screen before the mock code lands.
  static const Duration mockDelay = Duration(milliseconds: 600);

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette dark = AppPalette.dark;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SavedQr> bills = widget.pick ? const <SavedQr>[] : ref.watch(savedQrsProvider).value ?? const <SavedQr>[];
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double topBar = safe.top + AppSpacing.touchTarget + AppSpacing.h8 * 2;
    final double bottomBar = safe.bottom + AppSpacing.bottomEdge + AppSpacing.buttonHeight + AppSpacing.h8;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: dark.background,
        body: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Size screen = constraints.biggest;
            // The frame stays centred: the user moves the phone, not the frame. The hint pill needs room under it.
            final Rect bounds = Rect.fromLTRB(
              AppSpacing.gutter,
              topBar + AppSpacing.h8,
              screen.width - AppSpacing.gutter,
              screen.height - bottomBar - AppSpacing.touchTarget - AppSpacing.h16,
            );
            final Rect frame = ScanFrame.initial(bounds);

            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: _mocking
                      ? ColoredBox(color: dark.background)
                      : MobileScanner(
                          controller: _camera,
                          onDetect: _onDetect,
                          scanWindow: frame,
                          errorBuilder: (BuildContext _, MobileScannerException error) => _CameraProblem(error: error),
                        ),
                ),
                Positioned.fill(child: ScanOverlay(frame: frame)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: frame.bottom + AppSpacing.h16,
                  child: Center(child: _HintPill(text: l10n.scanHint)),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(AppSpacing.w8, safe.top + AppSpacing.h8, AppSpacing.w8, AppSpacing.h8),
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: l10n.commonClose,
                          onPressed: () => context.pop(),
                          icon: AppIcon(AppIcons.close, size: AppIconSize.large, color: dark.ink),
                        ),
                        Expanded(child: Text(l10n.scanTitle, textAlign: TextAlign.center, style: AppTypography.bodyStrong(dark))),
                        SizedBox.square(dimension: AppSpacing.touchTarget),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AppBottomActions(
                    actions: <Widget>[
                      if (bills.isNotEmpty)
                        AppButton(label: l10n.homeQuickFixedBills, variant: AppButtonVariant.secondary, icon: AppIcons.fixedBill, onPressed: () => _showBills(bills)),
                      AppButton(label: l10n.scanFromPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: _fromPhoto),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showBills(List<SavedQr> bills) async {
    final String? id = await AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSectionHeader(AppLocalizations.of(context).fixedBillsTitle.toUpperCase()),
          SizedBox(height: AppSpacing.h8),
          for (final (int index, SavedQr bill) in bills.indexed) ...<Widget>[
            if (index > 0) AppDivider(inset: AppSpacing.dividerBadgeInset),
            Builder(builder: (BuildContext sheet) => FixedBillTile(bill: bill, onTap: () => Navigator.of(sheet).pop(bill.id))),
          ],
        ],
      ),
    ).show<String>(context);

    if (id == null || !mounted) return;
    context.pushReplacement('${AppRoutes.qrConfirm}?${AppRoutes.idParam}=$id');
  }

  void _onDetect(BarcodeCapture capture) {
    final String? raw = capture.barcodes.map((Barcode code) => code.rawValue).nonNulls.firstOrNull;

    if (raw == null || raw.trim().isEmpty || _handling) return;
    _handle(raw);
  }

  Future<void> _fromPhoto() async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);

      if (image == null || !mounted) return;
      final BarcodeCapture? capture = await _camera.analyzeImage(image.path, formats: const <BarcodeFormat>[BarcodeFormat.qrCode]);
      final String? raw = capture?.barcodes.map((Barcode code) => code.rawValue).nonNulls.firstOrNull;

      AppLogger.info(LogFlow.qr, 'photo analysed', <String, Object?>{'found': raw != null});
      if (raw == null || raw.trim().isEmpty) {
        await AppMotion.failure();
        if (mounted) AppNotice(message: l10n.scanNoCode, kind: AppNoticeKind.error).show(context);

        return;
      }
      await _handle(raw);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.qr, 'photo scan failed', error, stackTrace);
      if (mounted) AppNotice(message: l10n.scanNoCode, kind: AppNoticeKind.error).show(context);
    }
  }

  /// Any code is a payment: nothing is refused, what the code does not say the user fills in.
  Future<void> _handle(String raw) async {
    _handling = true;
    try {
      final PaymentQr qr = PaymentQrReader.read(raw);

      AppLogger.info(LogFlow.qr, 'scanned', <String, Object?>{
        'bankTransfer': qr.isBankTransfer,
        'named': qr.payeeName != null,
        'amount': qr.amount != null,
        'dynamic': qr.isDynamic,
        'oneTime': qr.isOneTime,
        'pick': widget.pick,
      });
      await AppMotion.success();
      if (!mounted) return;
      if (widget.pick) {
        context.pop(qr);

        return;
      }
      context.pushReplacement(AppRoutes.qrConfirm, extra: qr);
    } finally {
      _handling = false;
    }
  }
}

/// The hint under the frame, readable over any camera picture.
class _HintPill extends StatelessWidget {
  const _HintPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette dark = AppPalette.dark;

    return DecoratedBox(
      decoration: BoxDecoration(color: dark.background.withValues(alpha: ScanFrame.dimOpacity), borderRadius: BorderRadius.circular(AppSpacing.rPill)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h8),
        child: Text(text, textAlign: TextAlign.center, style: AppTypography.caption(dark).copyWith(color: dark.ink)),
      ),
    );
  }
}

class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    // Always dark: the screen is a camera screen in both themes.
    final AppPalette palette = AppPalette.dark;
    final AppLocalizations l10n = AppLocalizations.of(context);

    AppLogger.warning(LogFlow.qr, 'camera unavailable', <String, Object?>{'code': error.errorCode.name});

    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AppIcon(AppIcons.camera, size: AppIconSize.large, color: palette.muted),
            SizedBox(height: AppSpacing.h12),
            Text(l10n.scanCameraDenied, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
          ],
        ),
      ),
    );
  }
}
