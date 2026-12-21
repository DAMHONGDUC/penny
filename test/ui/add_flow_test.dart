import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_amount_input.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/features/transactions/presentation/transactions_screen.dart';

import '../helpers/test_app.dart';

void main() {
  Finder amountEditable() => find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText));

  bool amountFocused(WidgetTester tester) => tester.widget<EditableText>(amountEditable()).focusNode.hasFocus;

  testWidgets('a pick from a sheet closes it and leaves the typed field unfocused', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    await tester.tap(amountEditable());
    await tester.pump();
    expect(amountFocused(tester), isTrue);

    await tester.tap(find.text('Tiền mặt').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('Đổi nguồn tiền'), findsOneWidget);
    await tester.tap(find.text('MoMo').hitTestable());
    await TestApp.settle(tester);

    expect(find.text('Đổi nguồn tiền'), findsNothing);
    expect(amountFocused(tester), isFalse);
    await app.close(tester);
  });

  testWidgets('a saved transaction returns to the Transactions tab with its row listed', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    await tester.enterText(amountEditable(), '50000');
    await tester.tap(find.text('Ăn uống').hitTestable().first);
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);

    expect(find.byType(TransactionsScreen), findsOneWidget);
    expect(find.text('Chi tiết'), findsNothing);
    expect(find.descendant(of: find.byType(TransactionsScreen), matching: find.textContaining('50.000')), findsWidgets);
    await app.close(tester);
  });

  testWidgets('a new transaction starts on Chưa rõ, so it saves with no category picked', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    await tester.enterText(amountEditable(), '20000');
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);

    final List<TransactionRow> rows = (await tester.runAsync(() => app.db.select(app.db.ledgerTransactions).get()))!;

    expect(rows.single.categoryId, 'other');
    expect(rows.single.categoryName, 'Chưa rõ');
    await app.close(tester);
  });

  testWidgets('Save with no amount scrolls back to the amount and shows its error', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    // Scroll the form away from the amount first.
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);

    expect(find.text('Nhập số tiền').hitTestable(), findsOneWidget);
    expect(find.byType(TransactionsScreen), findsNothing);
    await app.close(tester);
  });
}
