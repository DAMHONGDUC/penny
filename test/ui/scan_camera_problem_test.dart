import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/qr/presentation/scan_overlay.dart';
import 'package:penny/features/qr/presentation/scan_screen.dart';

import '../helpers/test_app.dart';

/// A camera that never starts, failing with [code].
final class _BrokenCamera extends MobileScannerPlatform {
  _BrokenCamera(this.code);

  final MobileScannerErrorCode code;

  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream<BarcodeCapture?>.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream<TorchState>.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream<double>.empty();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async => throw MobileScannerException(errorCode: code);
  @override
  Future<void> stop() async {}
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  const String denied = 'Penny cần quyền camera để quét mã. Bật trong Cài đặt của máy.';
  const String failed = 'Không mở được camera. Bạn có thể chọn mã QR từ ảnh.';

  Future<void> check(WidgetTester tester, MobileScannerErrorCode code, {required String shown, required String hidden}) async {
    final MobileScannerPlatform real = MobileScannerPlatform.instance;

    MobileScannerPlatform.instance = _BrokenCamera(code);
    addTearDown(() => MobileScannerPlatform.instance = real);
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.scan);
    await TestApp.settle(tester);
    expect(find.byType(ScanScreen), findsOneWidget);
    expect(find.text(shown), findsOneWidget);
    expect(find.text(hidden), findsNothing);

    // Inside the bright frame, so the overlay never dims part of it.
    final Rect frame = tester.widget<ScanOverlay>(find.byType(ScanOverlay)).frame;
    final Rect text = tester.getRect(find.text(shown));

    expect(text.left >= frame.left && text.right <= frame.right && text.top >= frame.top && text.bottom <= frame.bottom, isTrue, reason: '$text in $frame');
    await app.close(tester);
  }

  testWidgets('a refused camera permission points to Settings', (WidgetTester tester) async {
    await check(tester, MobileScannerErrorCode.permissionDenied, shown: denied, hidden: failed);
  });

  testWidgets('no camera on the phone does not blame the permission', (WidgetTester tester) async {
    await check(tester, MobileScannerErrorCode.unsupported, shown: failed, hidden: denied);
  });

  testWidgets('a camera that breaks does not blame the permission', (WidgetTester tester) async {
    await check(tester, MobileScannerErrorCode.genericError, shown: failed, hidden: denied);
  });
}
