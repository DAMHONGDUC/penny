import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show NavigationBar;
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/permissions/permission_guard.dart';

import '../helpers/fake_permissions.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('notifications refused before: turning the budget on shows the Settings guide, which opens Settings', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    app.permissions.states[AppPermission.notifications] = PermissionState.denied;
    await tester.tap(find.text('Đặt ngân sách ngày'));
    await TestApp.settle(tester);
    await tester.tap(find.text('300k'));
    await TestApp.settle(tester);

    expect(find.text('Bật quyền Thông báo cho Penny'), findsOneWidget);
    expect(app.permissions.requested, isEmpty);
    await tester.tap(find.text('Mở Cài đặt'));
    await TestApp.settle(tester);
    expect(app.permissions.settingsOpened, 1);
    expect(find.text('Bật quyền Thông báo cho Penny'), findsNothing);
    await app.close(tester);
  });

  testWidgets('never asked: turning the budget on asks the system, no guide', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    app.permissions.states[AppPermission.notifications] = PermissionState.undetermined;
    await tester.tap(find.text('Đặt ngân sách ngày'));
    await TestApp.settle(tester);
    await tester.tap(find.text('300k'));
    await TestApp.settle(tester);

    expect(app.permissions.requested, <AppPermission>[AppPermission.notifications]);
    expect(find.text('Bật quyền Thông báo cho Penny'), findsNothing);
    await app.close(tester);
  });

  testWidgets('Android: the guide goes through Permissions, but straight to Notifications', (WidgetTester tester) async {
    for (final (AppPermission permission, String step) in <(AppPermission, String)>[
      (AppPermission.camera, 'Choose Permissions, then Camera'),
      (AppPermission.notifications, 'Choose Notifications'),
    ]) {
      final TestApp app = await TestApp.pump(tester, language: 'en', overrides: [androidLookProvider.overrideWithValue(true)]);

      unawaited(PermissionGuideSheet(permission: permission, onOpenSettings: app.permissions.openSettings).show(tester.element(find.byType(NavigationBar))));
      await TestApp.settle(tester);
      expect(find.text(step), findsOneWidget);
      await app.close(tester);
    }
  });

  test('after the welcome pages only notifications are asked, never the camera or photos', () async {
    final FakePermissionGateway gateway = FakePermissionGateway()
      ..states[AppPermission.notifications] = PermissionState.undetermined
      ..states[AppPermission.camera] = PermissionState.undetermined
      ..states[AppPermission.photos] = PermissionState.undetermined;

    await PermissionGuard.askAfterOnboarding(gateway);

    expect(gateway.requested, <AppPermission>[AppPermission.notifications]);
  });
}
