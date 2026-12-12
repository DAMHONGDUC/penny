import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_palette.dart';

/// A saved bill's code as a PNG a bank app can read from Photos: dark on white with a quiet zone.
abstract final class QrPicture {
  static const int side = 1024;

  /// The quiet zone scanners need around the code.
  static const double margin = 96;

  static Future<Uint8List> png(String payload) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final QrPainter painter = QrPainter(
      data: payload,
      version: QrVersions.auto,
      gapless: true,
      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppPalette.qrInk),
      dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppPalette.qrInk),
    );

    canvas.drawRect(Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()), Paint()..color = AppPalette.qrPaper);
    canvas.translate(margin, margin);
    painter.paint(canvas, const Size.square(side - margin * 2));
    final ui.Image image = await recorder.endRecording().toImage(side, side);
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);

    image.dispose();
    if (data == null) throw StateError('QR picture not encoded');

    return data.buffer.asUint8List();
  }
}
