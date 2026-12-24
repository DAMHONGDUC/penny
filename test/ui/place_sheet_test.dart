import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_amount_input.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_text_field.dart';
import 'package:penny/features/transactions/presentation/widgets/place_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  const MethodChannel channel = MethodChannel('penny/location');
  int asked = 0;

  void answer(WidgetTester tester, Future<Object?> Function() reply) {
    asked = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall call) {
      asked++;

      return reply();
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
  }

  Finder inSheet(Finder finder) => find.descendant(of: find.byType(PlaceSheet), matching: finder);
  Finder button(String label) => find.widgetWithText(AppButton, label).hitTestable();

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await TestApp.settle(tester);
  }

  Future<TransactionRow> savedRow(WidgetTester tester, TestApp app) async =>
      (await tester.runAsync(() => app.db.select(app.db.ledgerTransactions).getSingle()))!;

  /// Add transaction with an amount typed and the location sheet open.
  Future<TestApp> openSheet(WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    // Not granted yet, so the add screen reads nothing by itself.
    app.permissions.states[AppPermission.location] = PermissionState.undetermined;
    await app.open(tester, AppRoutes.add);
    await tester.enterText(find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText)), '65000');
    await TestApp.scrollTo(tester, find.byType(PlaceValue).hitTestable());
    await tap(tester, find.byType(PlaceValue));
    expect(find.byType(PlaceSheet), findsOneWidget);

    return app;
  }

  testWidgets('the current location fills the place, saved with its coordinates, then deleted on the detail screen', (WidgetTester tester) async {
    answer(tester, () async => <String, Object?>{'latitude': 21.01845, 'longitude': 105.8552, 'name': '13 Lò Đúc, Hà Nội'});
    final TestApp app = await openSheet(tester);

    // Opening the sheet alone never reads the location.
    expect(asked, 0);
    await tap(tester, button('Dùng vị trí hiện tại'));
    expect(button('Mở bản đồ'), findsOneWidget);
    await tap(tester, inSheet(button('Lưu')));
    expect(find.text('13 Lò Đúc, Hà Nội'), findsOneWidget);
    await tap(tester, button('Lưu'));

    final TransactionRow row = await savedRow(tester, app);

    expect((row.placeName, row.latitude, row.longitude), ('13 Lò Đúc, Hà Nội', 21.01845, 105.8552));

    await app.open(tester, '${AppRoutes.transaction}?${AppRoutes.idParam}=${row.id}');
    await TestApp.scrollTo(tester, find.byType(PlaceValue).hitTestable());
    await tap(tester, find.byType(PlaceValue));
    await tap(tester, inSheet(button('Xoá')));
    expect((await savedRow(tester, app)).placeName, isNull);
    await app.close(tester);
  });

  testWidgets('no name found: the coordinates stand in, and clearing the text drops them', (WidgetTester tester) async {
    answer(tester, () async => <String, Object?>{'latitude': 21.01845, 'longitude': 105.8552});
    final TestApp app = await openSheet(tester);

    await tap(tester, button('Dùng vị trí hiện tại'));
    expect(find.text('21.01845, 105.85520'), findsOneWidget);
    await tester.enterText(inSheet(find.byType(AppTextField)), '');
    await tester.enterText(inSheet(find.byType(AppTextField)), 'Chợ Hôm');
    await TestApp.settle(tester);
    expect(button('Mở bản đồ'), findsNothing);
    await tap(tester, inSheet(button('Lưu')));
    await tap(tester, button('Lưu'));

    final TransactionRow row = await savedRow(tester, app);

    expect((row.placeName, row.latitude, row.longitude), ('Chợ Hôm', null, null));
    await app.close(tester);
  });

  testWidgets('a failed read says so and leaves the field to type in', (WidgetTester tester) async {
    answer(tester, () async => throw PlatformException(code: 'location'));
    final TestApp app = await openSheet(tester);

    await tester.tap(button('Dùng vị trí hiện tại'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Chưa lấy được vị trí'), findsOneWidget);
    expect(button('Dùng vị trí hiện tại'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('location refused before: the Settings guide shows and nothing is read', (WidgetTester tester) async {
    answer(tester, () async => null);
    final TestApp app = await openSheet(tester);

    app.permissions.states[AppPermission.location] = PermissionState.denied;
    await tap(tester, button('Dùng vị trí hiện tại'));
    expect(find.text('Bật quyền Vị trí cho Penny'), findsOneWidget);
    expect(asked, 0);
    await app.close(tester);
  });
}
