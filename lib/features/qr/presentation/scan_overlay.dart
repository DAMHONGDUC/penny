import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import 'scan_frame.dart';

/// Dims the camera around [frame] and draws its corners.
class ScanOverlay extends StatelessWidget {
  const ScanOverlay({super.key, required this.frame});

  final Rect frame;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.dark;

    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ScanOverlayPainter(
          frame: frame,
          dim: palette.background.withValues(alpha: ScanFrame.dimOpacity),
          corner: palette.ink,
          radius: AppSpacing.r24,
          stroke: AppSpacing.w4,
          cornerLength: AppSpacing.h48,
        ),
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  const _ScanOverlayPainter({
    required this.frame,
    required this.dim,
    required this.corner,
    required this.radius,
    required this.stroke,
    required this.cornerLength,
  });

  final Rect frame;
  final Color dim;
  final Color corner;
  final double radius;
  final double stroke;
  final double cornerLength;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect hole = RRect.fromRectAndRadius(frame, Radius.circular(radius));
    final Path outside = Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRRect(hole));
    final Paint line = Paint()
      ..color = corner
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(outside, Paint()..color = dim);
    // Only the four corners of the outline show: the frame reads as brackets, not a box.
    for (final Offset point in <Offset>[frame.topLeft, frame.topRight, frame.bottomLeft, frame.bottomRight]) {
      canvas.save();
      canvas.clipRect(Rect.fromCenter(center: point, width: cornerLength * 2, height: cornerLength * 2));
      canvas.drawRRect(hole, line);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter old) => old.frame != frame || old.dim != dim || old.corner != corner;
}
