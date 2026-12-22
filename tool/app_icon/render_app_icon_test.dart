// Draws Penny's launcher icon (a wallet with a coin) and writes the PNGs flutter_launcher_icons reads.
// Run: fvm flutter test tool/app_icon/render_app_icon_test.dart, then fvm dart run flutter_launcher_icons
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Shapes and colours mirror assets/icon/app_icon.svg.
const double size = 1024;
const Rect canvasRect = Rect.fromLTWH(0, 0, size, size);
const Rect walletRect = Rect.fromLTWH(216, 372, 592, 428);
const Rect coinRect = Rect.fromLTWH(426, 216, 268, 268);
const Color orangeTop = Color(0xFFFF8B4D);
const Color orangeBottom = Color(0xFFD2430C);
const Color clasp = Color(0xFFD9480F);
const Color walletTop = Color(0xFFFFFFFF);
const Color walletBottom = Color(0xFFFFE9DB);
const Color coinTop = Color(0xFFFFDC6B);
const Color coinBottom = Color(0xFFFFB91F);

void main() {
  testWidgets('render app icon', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await _write('assets/icon/app_icon.png', await _render(background: true, wallet: true));
      await _write('assets/icon/app_icon_background.png', await _render(background: true, wallet: false));
      // Full size on purpose: the 16% inset in ic_launcher.xml keeps it inside the adaptive safe zone.
      await _write('assets/icon/app_icon_foreground.png', await _render(background: false, wallet: true));
    });
  });
}

Future<Uint8List> _render({required bool background, required bool wallet}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);

  if (background) {
    canvas.drawRect(canvasRect, _vertical(0, size, orangeTop, orangeBottom));
  }
  if (wallet) {
    _drawWallet(canvas);
  }
  final ui.Image image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);

  return png!.buffer.asUint8List();
}

void _drawWallet(Canvas canvas) {
  final Paint walletPaint = _vertical(200, 830, walletTop, walletBottom);

  canvas
    ..drawOval(coinRect, _vertical(coinRect.top, coinRect.bottom, coinTop, coinBottom))
    ..drawRRect(RRect.fromRectAndRadius(walletRect, const Radius.circular(92)), walletPaint)
    ..drawRRect(
      RRect.fromLTRBAndCorners(588, 506, walletRect.right, 666, topLeft: const Radius.circular(80), bottomLeft: const Radius.circular(80)),
      Paint()..color = clasp,
    )
    ..drawCircle(const Offset(676, 586), 32, walletPaint);
}

Paint _vertical(double top, double bottom, Color from, Color to) =>
    Paint()..shader = ui.Gradient.linear(Offset(0, top), Offset(0, bottom), <Color>[from, to]);

Future<void> _write(String path, Uint8List bytes) => File(path).writeAsBytes(bytes, flush: true);
