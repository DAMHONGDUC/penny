import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_controls.dart';
import 'package:penny/features/bills/providers.dart';
import 'package:penny/features/qr/presentation/scan_screen.dart';

import '../helpers/test_app.dart';

void main() {
  ScanMode mode(WidgetTester tester) => tester.widget<AppSegmented<ScanMode>>(find.byType(AppSegmented<ScanMode>)).selected;

  // Mock scan keeps the QR scanner (a platform camera) off in tests; it only auto-scans when the screen opens on QR.
  const Map<String, Object> noCamera = <String, Object>{PreferenceKeys.mockScan: true};

  final List<Override> billsOn = <Override>[billPhotosProvider.overrideWithValue(true)];

  testWidgets('the camera screen switches between Hoá đơn and QR, each with its own buttons', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: noCamera, overrides: billsOn);
    await app.open(tester, '${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}');

    expect(mode(tester), ScanMode.receipt);
    expect(find.text('Chụp'), findsOneWidget);
    expect(find.text('Để cả tờ hoá đơn trong khung hình'), findsOneWidget);

    await tester.tap(find.text('Mã QR'));
    await TestApp.settle(tester);
    expect(mode(tester), ScanMode.qr);
    expect(find.text('Chụp'), findsNothing);

    await tester.tap(find.text('Hoá đơn'));
    await TestApp.settle(tester);
    expect(find.text('Chụp'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the Bill mode with the camera refused shows the guide, then says why there is no picture', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: noCamera, overrides: billsOn);

    app.permissions.states[AppPermission.camera] = PermissionState.denied;
    await app.open(tester, '${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}');
    await TestApp.settle(tester);
    expect(find.text('Bật quyền Camera cho Penny'), findsOneWidget);

    await tester.tap(find.text('Để sau'));
    await TestApp.settle(tester);
    expect(find.text('Bật quyền Camera cho Penny'), findsNothing);
    expect(find.text('Không mở được camera. Bật quyền camera trong Cài đặt của máy, hoặc chọn Từ ảnh.'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('"Chụp hoá đơn" on the add screen opens the camera screen on Hoá đơn', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: noCamera, overrides: billsOn);
    await app.open(tester, AppRoutes.add);
    await tester.tap(find.bySemanticsLabel('Chụp hoá đơn'));
    await TestApp.settle(tester);

    expect(mode(tester), ScanMode.receipt);
    await app.close(tester);
  });

  testWidgets('with bill photos and bill reading off the camera screen only reads a QR', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: noCamera);
    await app.open(tester, '${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}');

    expect(find.byType(AppSegmented<ScanMode>), findsNothing);
    expect(find.text('Chụp'), findsNothing);
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('picking a QR for a fixed bill shows no switch', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: noCamera);
    await app.open(tester, '${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.pickMode}');

    expect(find.byType(AppSegmented<ScanMode>), findsNothing);
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('in the light theme the camera screen is dark, and the clock is readable again after it', (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final TestApp app = await TestApp.pump(tester, preferences: noCamera, overrides: billsOn);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);

    await app.open(tester, '${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}');
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);
    expect(Theme.of(tester.element(find.text('Từ ảnh'))).brightness, Brightness.dark);

    await tester.tap(find.byTooltip('Đóng'));
    await TestApp.settle(tester);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
    await app.close(tester);
  });
}
