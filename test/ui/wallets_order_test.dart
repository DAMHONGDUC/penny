import 'package:drift/drift.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';

import '../helpers/test_app.dart';

/// The sources' ids in their saved order, read straight from the table.
Future<List<String>> _order(WidgetTester tester, TestApp app) async => (await tester.runAsync(
      () => (app.db.select(app.db.wallets)..orderBy(<OrderingTerm Function($WalletsTable)>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)])).get(),
    ))!
        .map((WalletRow w) => w.id)
        .toList();

/// Drags the row showing [from] onto the row showing [to], with or without holding it first.
Future<void> _drag(WidgetTester tester, String from, String to, {bool hold = false}) async {
  final Offset a = tester.getCenter(find.text(from));
  final Offset b = tester.getCenter(find.text(to));
  final TestGesture gesture = await tester.startGesture(a);

  if (hold) await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  for (int step = 1; step <= 5; step++) {
    await gesture.moveTo(Offset.lerp(a, b, step / 5)!);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await TestApp.settle(tester);
}

void main() {
  testWidgets('after Sửa a source moves without holding, twice in a row, and Xong leaves edit mode', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    await tester.tap(find.text('Sửa'));
    await TestApp.settle(tester);
    expect(find.text('Xong'), findsOneWidget);

    await _drag(tester, 'Vietcombank', 'BIDV');
    expect((await _order(tester, app)).take(4), <String>['cash', 'vietinbank', 'bidv', 'vcb']);

    await _drag(tester, 'Vietcombank', 'VietinBank');
    expect((await _order(tester, app)).take(4), <String>['cash', 'vcb', 'vietinbank', 'bidv']);

    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    expect(find.text('Sửa'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('holding a source enters edit mode and moves it', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    await _drag(tester, 'Vietcombank', 'BIDV', hold: true);

    expect(find.text('Xong'), findsOneWidget);
    expect((await _order(tester, app)).take(4), <String>['cash', 'vietinbank', 'bidv', 'vcb']);
    await app.close(tester);
  });

  testWidgets('a source stays in its part: a bank dragged onto a credit line does not join the credit lines', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    await tester.tap(find.text('Sửa'));
    await TestApp.settle(tester);
    await _drag(tester, 'MoMo', 'VietinBank Credit');

    final List<String> order = await _order(tester, app);
    expect(order.sublist(6), <String>['vcb_credit', 'vietinbank_credit', 'bidv_credit', 'tcb_credit', 'momo_later']);
    await app.close(tester);
  });
}
