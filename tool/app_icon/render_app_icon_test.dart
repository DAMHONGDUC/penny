// Draws Penny's launcher icon with the app's own font and writes the PNGs flutter_launcher_icons reads.
// Run: flutter test tool/app_icon/render_app_icon_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const double size = 1024;
const Color orangeTop = Color(0xFFE8692E);
const Color orangeBottom = Color(0xFFC2410C);
const Color coin = Color(0xFFFFFFFF);
const Color shadow = Color(0x33000000);

/// Coin size as a part of the icon; Android's adaptive foreground needs it inside the 66% safe zone.
const double coinFull = 0.58;
const double coinAdaptive = 0.46;

void main() {
  testWidgets('render app icon', (WidgetTester tester) async {
    await tester.runAsync(() async {
      final FontLoader font = FontLoader('BeVietnamPro')..addFont(rootBundle.load('assets/fonts/BeVietnamPro-SemiBold.ttf'));

      await font.load();
      await _write('assets/icon/app_icon.png', await _render(background: true, coinRatio: coinFull));
      await _write('assets/icon/app_icon_foreground.png', await _render(background: false, coinRatio: coinAdaptive));
    });
  });
}

Future<Uint8List> _render({required bool background, required double coinRatio}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  const Offset center = Offset(size / 2, size / 2);
  final double radius = size * coinRatio / 2;

  if (background) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, size), <Color>[orangeTop, orangeBottom]),
    );
  }
  canvas
    ..drawCircle(center + Offset(0, radius * 0.06), radius, Paint()..color = shadow..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.06))
    ..drawCircle(center, radius, Paint()..color = coin)
    ..drawCircle(center, radius * 0.82, Paint()..color = orangeBottom.withValues(alpha: 0.12)..style = PaintingStyle.stroke..strokeWidth = radius * 0.05);
  final TextPainter letter = TextPainter(
    text: TextSpan(text: 'P', style: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600, fontSize: radius * 1.25, color: orangeBottom, height: 1)),
    textDirection: TextDirection.ltr,
  )..layout();

  // The P's weight sits in its bowl, so it is nudged down to look centred.
  letter.paint(canvas, center - Offset(letter.width / 2, letter.height / 2) + Offset(0, radius * 0.09));
  final ui.Image image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);

  return png!.buffer.asUint8List();
}

Future<void> _write(String path, Uint8List bytes) => File(path).writeAsBytes(bytes, flush: true);
