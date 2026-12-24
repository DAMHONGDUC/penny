import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_amount_input.dart';
import 'package:penny/features/transactions/domain/entities/add_prefill.dart';
import 'package:penny/features/transactions/domain/entities/transaction_place.dart';
import 'package:penny/features/transactions/providers.dart';

import '../helpers/test_app.dart';

void main() {
  const MethodChannel channel = MethodChannel('penny/location');
  const Map<String, Object?> fix = <String, Object?>{'latitude': 21.01845, 'longitude': 105.8552, 'name': '13 Lò Đúc, Hà Nội'};
  int asked = 0;

  void answer(WidgetTester tester, Future<Object?> Function() reply) {
    asked = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall _) {
      asked++;

      return reply();
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
  }

  Future<TransactionRow> savedRow(WidgetTester tester, TestApp app) async =>
      (await tester.runAsync(() => app.db.select(app.db.ledgerTransactions).getSingle()))!;

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
  }

  testWidgets('the add screen shows where the phone is and saves it', (WidgetTester tester) async {
    answer(tester, () async => fix);
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.add);
    expect(find.text('13 Lò Đúc, Hà Nội', skipOffstage: false), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText)), '65000');
    await tapSave(tester);
    final TransactionRow row = await savedRow(tester, app);

    expect((row.placeName, row.latitude, row.longitude), ('13 Lò Đúc, Hà Nội', 21.01845, 105.8552));
    expect(asked, 1);
    await app.close(tester);
  });

  testWidgets('a save never waits: the place comes to the saved transaction later', (WidgetTester tester) async {
    final Completer<Object?> slow = Completer<Object?>();

    answer(tester, () => slow.future);
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.add);
    await tester.enterText(find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText)), '65000');
    await tapSave(tester);
    expect((await savedRow(tester, app)).placeName, isNull);
    slow.complete(fix);
    await TestApp.settle(tester);
    expect((await savedRow(tester, app)).placeName, '13 Lò Đúc, Hà Nội');
    await app.close(tester);
  });

  testWidgets('a quick note gets its place too; one from another day does not', (WidgetTester tester) async {
    for (final (String text, String? place) in <(String, String?)>[('cà phê 45k', '13 Lò Đúc, Hà Nội'), ('hôm qua cà phê 45k', null)]) {
      answer(tester, () async => fix);
      final TestApp app = await TestApp.pump(tester);

      await app.open(tester, AppRoutes.quickNote);
      await tester.enterText(find.byType(TextField).last, text);
      await tester.tap(find.bySemanticsLabel('Gửi'));
      await TestApp.settle(tester);
      await tapSave(tester);
      expect((await savedRow(tester, app)).placeName, place);
      await app.close(tester);
    }
  });

  testWidgets('refused, off or failing: the transaction is saved without a place and nothing is said', (WidgetTester tester) async {
    for (final PermissionState state in <PermissionState>[PermissionState.denied, PermissionState.granted]) {
      answer(tester, () async => throw PlatformException(code: 'location'));
      final TestApp app = await TestApp.pump(tester);

      app.permissions.states[AppPermission.location] = state;
      await app.open(tester, AppRoutes.add, extra: AddPrefill(amount: 90000, title: 'Phở', at: DateTime.now()));
      await tapSave(tester);
      expect((await savedRow(tester, app)).placeName, isNull);
      expect(asked > 0, state == PermissionState.granted);
      expect(find.textContaining('Chưa lấy được vị trí'), findsNothing);
      await app.close(tester);
    }
  });

  testWidgets('a place the user typed is never replaced', (WidgetTester tester) async {
    answer(tester, () async => fix);
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.add, extra: AddPrefill(amount: 90000, title: 'Phở', at: DateTime.now()));
    await tapSave(tester);
    final String id = (await savedRow(tester, app)).id;

    await tester.runAsync(() => app.container(tester).read(transactionRepositoryProvider).fillPlace(id, const TransactionPlace(name: 'Khác')));
    expect((await savedRow(tester, app)).placeName, '13 Lò Đúc, Hà Nội');
    await app.close(tester);
  });

  testWidgets('the location is asked as the tabs show, once per launch, and only while the system can', (WidgetTester tester) async {
    for (final (PermissionState state, List<AppPermission> requested) in <(PermissionState, List<AppPermission>)>[
      (PermissionState.undetermined, <AppPermission>[AppPermission.location]),
      (PermissionState.denied, <AppPermission>[]),
    ]) {
      final TestApp app = await TestApp.pump(tester, permissions: <AppPermission, PermissionState>{AppPermission.location: state});

      expect(app.permissions.requested, requested);
      await tester.tap(find.byType(NavigationDestination).evaluate().isEmpty ? find.bySemanticsLabel('Giao dịch').first : find.text('Giao dịch').last);
      await TestApp.settle(tester);
      expect(app.permissions.requested, requested);
      await app.close(tester);
    }
  });
}
