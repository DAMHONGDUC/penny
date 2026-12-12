import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/qr/presentation/scan_frame.dart';

void main() {
  test('the frame is a centred square at its share of the shorter edge', () {
    const Rect bounds = Rect.fromLTWH(20, 100, 360, 500);
    final Rect frame = ScanFrame.initial(bounds);

    expect(frame.center, offsetMoreOrLessEquals(bounds.center));
    expect(frame.width, closeTo(360 * ScanFrame.share, 0.001));
    expect(frame.width, frame.height);
  });
}
