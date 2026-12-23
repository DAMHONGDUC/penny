import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/temp_files.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';

/// The live back camera for the camera screen's bill mode; [ReceiptCameraState.capture] takes the bill photo.
/// Started when the mode opens and released when it closes, so it never holds the camera the QR scanner needs.
class ReceiptCamera extends ConsumerStatefulWidget {
  const ReceiptCamera({super.key});

  @override
  ConsumerState<ReceiptCamera> createState() => ReceiptCameraState();
}

class ReceiptCameraState extends ConsumerState<ReceiptCamera> {
  CameraController? _controller;

  /// No camera on this device (the simulator) or it was refused: the screen still offers "From photo".
  bool _unavailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _start());
  }

  Future<void> _start() async {
    if (!mounted) return;
    try {
      // Asked here, not by the camera plugin: on Android it never answers once the camera was refused.
      if (!await PermissionGuard.ensure(context, ref, AppPermission.camera)) throw CameraException('denied', 'the camera is not allowed');
      if (!mounted) return;
      final List<CameraDescription> cameras = await availableCameras();
      final CameraDescription? back = cameras.where((CameraDescription camera) => camera.lensDirection == CameraLensDirection.back).firstOrNull ?? cameras.firstOrNull;

      if (back == null) throw CameraException('none', 'no camera on this device');
      final CameraController controller = CameraController(back, ResolutionPreset.high, enableAudio: false);

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();

        return;
      }
      setState(() => _controller = controller);
      AppLogger.info(LogFlow.bills, 'receiptCamera/open', 'receipt camera is on');
    } catch (error, stackTrace) {
      AppLogger.warning(LogFlow.bills, 'receiptCamera/unavailable', 'receipt camera is not available', <String, Object?>{'error': '$error', 'stack': stackTrace.toString().split('\n').first});
      if (mounted) setState(() => _unavailable = true);
    }
  }

  /// The photo, or null when the camera is not ready or the shot failed.
  Future<Uint8List?> capture() async {
    final CameraController? controller = _controller;

    if (controller == null || !controller.value.isInitialized || controller.value.isTakingPicture) return null;
    try {
      final XFile shot = await controller.takePicture();

      final Uint8List photo = await shot.readAsBytes();

      await TempFiles.delete(shot.path);

      return photo;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'receiptCamera/take', 'could not take the receipt photo', error, stackTrace, <String, Object?>{'from': 'camera screen'});

      return null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Always dark: the screen is a camera screen in both themes.
    final AppPalette dark = AppPalette.dark;
    final CameraController? controller = _controller;

    if (_unavailable) {
      return ColoredBox(
        color: dark.background,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.w24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppIcon(AppIcons.camera, size: AppIconSize.large, color: dark.muted),
                SizedBox(height: AppSpacing.h12),
                Text(AppLocalizations.of(context).scanReceiptNoCamera, textAlign: TextAlign.center, style: AppTypography.caption(dark)),
              ],
            ),
          ),
        ),
      );
    }
    if (controller == null) return ColoredBox(color: dark.background);

    // Fills the screen like the QR scanner: cropped, never letterboxed.
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.previewSize?.height ?? 1,
          height: controller.value.previewSize?.width ?? 1,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}
