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
import '../domain/viet_qr.dart';
import 'qr_messages.dart';

/// Scan (04 entry): the camera, "From photo", and the fixed bills one tap away.
/// In pick mode it returns the payload to the caller instead of opening the confirm screen.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.pick = false});

  final bool pick;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final MobileScannerController _camera = MobileScannerController(formats: const <BarcodeFormat>[BarcodeFormat.qrCode]);

  /// One code at a time: the camera keeps reporting the same code while it is in view.
  bool _handling = false;
  String? _lastRefused;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SavedQr> bills = widget.pick ? const <SavedQr>[] : ref.watch(savedQrsProvider).value ?? const <SavedQr>[];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(tooltip: l10n.commonClose, onPressed: () => context.pop(), icon: const AppIcon(AppIcons.close, size: AppIconSize.large)),
        title: Text(l10n.scanTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.r24),
              child: AspectRatio(
                aspectRatio: 1,
                child: MobileScanner(
                  controller: _camera,
                  onDetect: _onDetect,
                  errorBuilder: (BuildContext _, MobileScannerException error) => _CameraProblem(error: error),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.h12),
            Text(l10n.scanHint, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
            if (bills.isNotEmpty) ...<Widget>[
              SizedBox(height: AppSpacing.sectionGap),
              AppSectionHeader(l10n.fixedBillsTitle.toUpperCase()),
              SizedBox(height: AppSpacing.h8),
              AppCard(
                child: Column(
                  children: <Widget>[
                    for (final (int index, SavedQr bill) in bills.indexed) ...<Widget>[
                      if (index > 0) const AppDivider(),
                      FixedBillTile(bill: bill, onTap: () => context.pushReplacement('${AppRoutes.qrConfirm}?${AppRoutes.idParam}=${bill.id}')),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[AppButton(label: l10n.scanFromPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: _fromPhoto)],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    final String? raw = capture.barcodes.map((Barcode code) => code.rawValue).nonNulls.firstOrNull;

    if (raw == null || _handling || raw == _lastRefused) return;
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
      if (raw == null) {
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

  Future<void> _handle(String raw) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    _handling = true;
    try {
      final VietQr qr = VietQrCodec.parse(raw);

      AppLogger.info(LogFlow.qr, 'scanned', <String, Object?>{'bank': qr.bankBin, 'dynamic': qr.isDynamic, 'oneTime': qr.isOneTime, 'pick': widget.pick});
      await AppMotion.success();
      if (!mounted) return;
      if (widget.pick) {
        context.pop(qr);

        return;
      }
      context.pushReplacement(AppRoutes.qrConfirm, extra: qr);
    } on VietQrInvalid catch (error) {
      AppLogger.warning(LogFlow.qr, 'refused', <String, Object?>{'problem': error.problem.name});
      _lastRefused = raw;
      await AppMotion.failure();
      if (mounted) AppNotice(message: QrMessages.of(l10n, error.problem), kind: AppNoticeKind.error).show(context);
    } finally {
      _handling = false;
    }
  }
}

class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    AppLogger.warning(LogFlow.qr, 'camera unavailable', <String, Object?>{'code': error.errorCode.name});

    return ColoredBox(
      color: palette.track,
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
