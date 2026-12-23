import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/bootstrap/core_providers.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/temp_files.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../bill_scan/providers.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../../fixed_bills/presentation/fixed_bill_tile.dart';
import '../../fixed_bills/providers.dart';
import '../../transactions/domain/entities/add_prefill.dart';
import '../domain/payment_qr.dart';
import '../providers.dart';
import 'scan_frame.dart';
import 'receipt_camera.dart';
import 'scan_overlay.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// What the camera screen is doing: reading a payment QR, or a shop bill.
enum ScanMode { qr, receipt }

/// The camera screen (Home's top row): a switch picks QR (a payment code) or Bill (read into the add form).
/// In pick mode it only reads a QR and returns it to the caller.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.pick = false, this.receipt = false});

  final bool pick;

  /// Opens on Bill ("Snap a bill", the quick note's camera) instead of QR.
  final bool receipt;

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

  /// The Bill mode is offered: not while picking a code, nor in a build that cannot read bills.
  late final bool _offersReceipt = !widget.pick && ref.read(billModeProvider);

  late ScanMode _mode = widget.receipt && _offersReceipt ? ScanMode.receipt : ScanMode.qr;
  final GlobalKey<ReceiptCameraState> _receiptCamera = GlobalKey<ReceiptCameraState>();
  bool _shooting = false;

  /// A bill is being read: the screen says so and takes no second one.
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    if (_mocking && _mode == ScanMode.qr) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) => _mock());
    } else if (_mode == ScanMode.qr) {
      // The scanner asks for the camera itself; once it was refused, show how to turn it back on. The Bill mode asks on its own.
      WidgetsBinding.instance.addPostFrameCallback((Duration _) => PermissionGuard.guideIfDenied(context, ref, AppPermission.camera));
    }
  }

  /// One camera at a time: leaving QR releases the scanner before the photo camera starts, and back again.
  void _switch(ScanMode mode) {
    if (mode == _mode) return;
    AppLogger.info(LogFlow.qr, 'scan/changeMode', 'camera mode changed', <String, Object?>{'mode': mode.name});
    if (mode == ScanMode.receipt) {
      _controller?.dispose();
      _controller = null;
    }
    setState(() => _mode = mode);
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
    // Only money out is paid from here; a recurring income has no code to pay.
    final List<SavedQr> bills = widget.pick ? const <SavedQr>[] : (ref.watch(savedQrsProvider).value ?? const <SavedQr>[]).where((SavedQr bill) => !bill.isIncome).toList();
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double topBar = safe.top + AppSpacing.touchTarget + AppSpacing.h8 * 2;
    final double bottomBar = safe.bottom + AppSpacing.bottomEdge + AppSpacing.buttonHeight + AppSpacing.h8;
    final bool receipt = _mode == ScanMode.receipt;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      // Dark in either theme, so its buttons and switch take the dark colours too.
      child: Theme(data: AppTheme.dark(ref.watch(appStyleProvider), ref.watch(androidLookProvider)), child: Scaffold(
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
                  child: receipt
                      ? ReceiptCamera(key: _receiptCamera)
                      : _mocking
                      ? ColoredBox(color: dark.background)
                      : MobileScanner(
                          controller: _camera,
                          onDetect: _onDetect,
                          scanWindow: frame,
                          errorBuilder: (BuildContext _, MobileScannerException error) {
                            return _CameraProblem(error: error, frame: frame);
                          },
                        ),
                ),
                if (!receipt) Positioned.fill(child: ScanOverlay(frame: frame)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: receipt ? bounds.bottom : frame.bottom + AppSpacing.h16,
                  child: Center(child: _HintPill(text: receipt ? l10n.scanReceiptHint : l10n.scanHint)),
                ),
                if (_reading) Positioned.fill(child: _ReadingBill(dark: dark)),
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
                        Expanded(
                          child: _reading
                              ? const SizedBox.shrink()
                              : !_offersReceipt
                              ? Text(l10n.scanTitle, textAlign: TextAlign.center, style: AppTypography.bodyStrong(dark))
                              : Center(
                                  child: AppSegmented<ScanMode>(
                                    shrinkWrap: true,
                                    segments: <AppSegment<ScanMode>>[
                                      AppSegment<ScanMode>(ScanMode.qr, l10n.scanModeQr),
                                      AppSegment<ScanMode>(ScanMode.receipt, l10n.scanModeReceipt),
                                    ],
                                    selected: _mode,
                                    onChanged: _switch,
                                  ),
                                ),
                        ),
                        SizedBox.square(dimension: AppSpacing.touchTarget),
                      ],
                    ),
                  ),
                ),
                if (!_reading)
                  Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AppBottomActions(
                    actions: receipt
                        ? <Widget>[
                            AppButton(label: l10n.scanFromPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: _receiptFromPhoto),
                            AppButton(label: l10n.scanReceiptShoot, icon: AppIcons.camera, onPressed: _shooting ? null : _shoot),
                          ]
                        : <Widget>[
                            if (bills.isNotEmpty)
                              AppButton(label: l10n.scanFixedExpenses, variant: AppButtonVariant.secondary, icon: AppIcons.fixedBill, onPressed: () => _showBills(bills)),
                            AppButton(label: l10n.scanFromPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: _fromPhoto),
                          ],
                  ),
                ),
              ],
            );
          },
        ),
      )),
    );
  }

  Future<void> _showBills(List<SavedQr> bills) async {
    final String? id = await AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSectionHeader(AppLocalizations.of(context).fixedBillsTitle),
          SizedBox(height: AppSpacing.h8),
          for (final (int index, SavedQr bill) in bills.indexed) ...<Widget>[
            if (index > 0) const AppDivider(),
            Builder(builder: (BuildContext sheet) {
              return FixedBillTile(bill: bill, onTap: () => Navigator.of(sheet).pop(bill.id));
            }),
          ],
        ],
      ),
    ).show<String>(context);

    if (id == null || !mounted) return;
    context.pushReplacement('${AppRoutes.qrConfirm}?${AppRoutes.idParam}=$id');
  }

  /// Bill: the shot is read into the add form, or attached to it where only bill photos are on.
  Future<void> _shoot() async {
    setState(() => _shooting = true);
    final Uint8List? photo = await _receiptCamera.currentState?.capture();

    if (!mounted) return;
    setState(() => _shooting = false);
    if (photo == null) {
      await AppMotion.failure();
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);

      return;
    }
    await _openAdd(photo);
  }

  /// Bill from the library: a bill photo taken earlier.
  Future<void> _receiptFromPhoto() async {
    try {
      final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);

      if (image == null) return;
      final Uint8List photo = await image.readAsBytes();

      // The picker hands over a copy of its own; the photo in the library stays.
      await TempFiles.delete(image.path);
      if (mounted) await _openAdd(photo);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'photo/pick', 'could not pick a bill photo', error, stackTrace);
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _openAdd(Uint8List photo) async {
    AppLogger.info(LogFlow.bills, 'photo/take', 'bill photo taken', <String, Object?>{'bytes': photo.length});
    if (ref.read(billScanProvider)) return _readBill(photo);
    await AppMotion.success();
    if (mounted) context.pushReplacement(AppRoutes.add, extra: photo);
  }

  /// Reads the bill, then opens the add form filled in; the photo itself goes no further.
  Future<void> _readBill(Uint8List photo) async {
    setState(() => _reading = true);
    try {
      final AddPrefill bill = await ref.read(billReaderProvider).read(photo, DateTime.now());

      if (!mounted) return;
      if (bill.isEmpty) {
        AppNotice(message: AppLocalizations.of(context).scanBillNothing).show(context);
      } else {
        await AppMotion.success();
      }
      if (mounted) context.pushReplacement(AppRoutes.add, extra: bill);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'scan/open', 'could not open the add form from a bill', error, stackTrace);
      if (!mounted) return;
      setState(() => _reading = false);
      AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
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

      AppLogger.info(LogFlow.qr, 'scan/readPhoto', 'photo searched for a QR code', <String, Object?>{'found': raw != null});
      if (raw == null || raw.trim().isEmpty) {
        await AppMotion.failure();
        if (mounted) AppNotice(message: l10n.scanNoCode, kind: AppNoticeKind.error).show(context);

        return;
      }
      await _handle(raw);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.qr, 'scan/readPhoto', 'could not search the photo for a QR code', error, stackTrace);
      if (mounted) AppNotice(message: l10n.scanNoCode, kind: AppNoticeKind.error).show(context);
    }
  }

  /// Any code is a payment: nothing is refused, what the code does not say the user fills in.
  Future<void> _handle(String raw) async {
    _handling = true;
    try {
      final PaymentQr qr = PaymentQrReader.read(raw);

      AppLogger.info(LogFlow.qr, 'scan/read', 'payment QR read', <String, Object?>{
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

/// Over the camera while a bill is read; the close button above it stays free.
class _ReadingBill extends StatelessWidget {
  const _ReadingBill({required this.dark});

  final AppPalette dark;

  @override
  Widget build(BuildContext context) {
    final String text = AppLocalizations.of(context).scanBillReading;

    return ColoredBox(
      color: dark.background,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AppLoading(page: true, color: dark.primary, semanticLabel: text),
          SizedBox(height: AppSpacing.h16),
          Text(text, textAlign: TextAlign.center, style: AppTypography.body(dark)),
        ],
      ),
    );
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
  const _CameraProblem({required this.error, required this.frame});

  final MobileScannerException error;

  /// The message stays inside it: the overlay dims everything around.
  final Rect frame;

  @override
  Widget build(BuildContext context) {
    // Always dark: the screen is a camera screen in both themes.
    final AppPalette palette = AppPalette.dark;
    final AppLocalizations l10n = AppLocalizations.of(context);

    AppLogger.warning(LogFlow.qr, 'scan/cameraUnavailable', 'scan camera is not available', <String, Object?>{'code': error.errorCode.name});

    return ColoredBox(
      color: palette.background,
      child: Stack(
        children: <Widget>[
          Positioned.fromRect(
            rect: frame,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.w24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  AppIcon(AppIcons.camera, size: AppIconSize.large, color: palette.muted),
                  SizedBox(height: AppSpacing.h12),
                  Text(
                    error.errorCode == MobileScannerErrorCode.permissionDenied ? l10n.scanCameraDenied : l10n.scanCameraFailed,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption(palette),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
