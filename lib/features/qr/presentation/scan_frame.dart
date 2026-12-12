import 'dart:ui';

/// The fixed square in the middle of the camera; only codes inside it are read.
final class ScanFrame {
  const ScanFrame._();

  /// Side, as a share of the shorter edge of the space around it.
  static const double share = 0.72;

  /// The dimmed camera around the frame.
  static const double dimOpacity = 0.55;

  static Rect initial(Rect bounds) => Rect.fromCenter(center: bounds.center, width: bounds.shortestSide * share, height: bounds.shortestSide * share);
}
