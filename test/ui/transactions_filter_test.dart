import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText, FocusManager, Widget;
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../helpers/test_app.dart';

void main() {
  Future<void> add(TestApp app, WidgetTester tester, {required String note, required CategoryKind kind, required int amount}) async => tester.runAsync(
        () => LocalTransactionRepository(app.db).add(
          TransactionDraft(
            kind: kind,
            amount: amount,
            categoryId: kind == CategoryKind.income ? 'salary' : 'food',
            categoryName: kind == CategoryKind.income ? 'Lương' : 'Ăn uống',
            categoryIcon: 'food',
            categoryRole: CategoryRole.spending,
            walletId: 'cash',
            note: note,
            occurredAt: DateTime.now(),
          ),
        ),
      );

  testWidgets('the filter sheet narrows the tab, shows a chip, and the chip cross clears it', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await add(app, tester, note: 'Phở bò', kind: CategoryKind.expense, amount: 85000);
    await add(app, tester, note: 'Lương tháng', kind: CategoryKind.income, amount: 9000000);
    await app.open(tester, AppRoutes.transactions);
    expect(find.text('Phở bò'), findsOneWidget);
    expect(find.text('Lương tháng'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bộ lọc'));
    await TestApp.settle(tester);
    expect(find.text('Lọc giao dịch'), findsOneWidget);
    await tester.tap(find.text('Thu').last);
    await TestApp.settle(tester);
    await tester.tap(find.text('Xem kết quả'));
    await TestApp.settle(tester);

    expect(find.text('Lương tháng'), findsOneWidget);
    expect(find.text('Phở bò'), findsNothing);
    expect(find.bySemanticsLabel('Bộ lọc, 1 đang bật'), findsOneWidget);

    // An active chip has no cross: its own sheet's Reset clears it.
    await tester.ensureVisible(find.bySemanticsLabel('Thu'));
    await tester.tap(find.bySemanticsLabel('Thu'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Đặt lại'));
    await TestApp.settle(tester);
    expect(find.text('Phở bò'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a day is one section under its title, its rows parted by a short divider', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await add(app, tester, note: 'Phở bò', kind: CategoryKind.expense, amount: 85000);
    await add(app, tester, note: 'Lương tháng', kind: CategoryKind.income, amount: 9000000);
    await app.open(tester, AppRoutes.transactions);

    // One title for the day; the rows still give their date and time.
    expect(find.text('Hôm nay'), findsOneWidget);
    final Iterable<AppDivider> dividers = tester.widgetList<AppDivider>(find.byType(AppDivider));
    expect(dividers.length, 1);
    expect(dividers.single.indent, greaterThan(0));
    await app.close(tester);
  });

  testWidgets('a group chip opens only its own section', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await add(app, tester, note: 'Phở bò', kind: CategoryKind.expense, amount: 85000);
    await add(app, tester, note: 'Lương tháng', kind: CategoryKind.income, amount: 9000000);
    await app.open(tester, AppRoutes.transactions);

    await tester.ensureVisible(find.bySemanticsLabel('Loại'));
    await tester.tap(find.bySemanticsLabel('Loại'));
    await TestApp.settle(tester);
    expect(find.text('Lọc giao dịch'), findsNothing);
    expect(find.text('SẮP XẾP'), findsNothing);
    await tester.tap(find.text('Chi').last);
    await TestApp.settle(tester);
    await tester.tap(find.text('Xem kết quả'));
    await TestApp.settle(tester);

    expect(find.text('Phở bò'), findsOneWidget);
    expect(find.text('Lương tháng'), findsNothing);
    await app.close(tester);
  });

  testWidgets('the detail edits its description on the card and saves when the field is left', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await add(app, tester, note: 'Phở bò', kind: CategoryKind.expense, amount: 85000);
    await app.open(tester, AppRoutes.transactions);
    await tester.tap(find.text('Phở bò'));
    await TestApp.settle(tester);

    // Card 1 holds the title, then the description that carries the old note.
    await tester.enterText(find.byWidgetPredicate((Widget w) => w is EditableText && w.controller.text == 'Phở bò'), 'Bún chả');
    FocusManager.instance.primaryFocus?.unfocus();
    await TestApp.settle(tester);
    // Leaving the field saved it: the stored description is the new one.
    final List<TransactionRow> rows = (await tester.runAsync(() => app.db.select(app.db.ledgerTransactions).get()))!;

    expect(rows.single.note, 'Bún chả');
    await app.close(tester);
  });

  testWidgets('the category card opens every category from "Xem tất cả"', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await add(app, tester, note: 'Phở bò', kind: CategoryKind.expense, amount: 85000);
    await app.open(tester, AppRoutes.transactions);
    await tester.tap(find.text('Phở bò'));
    await TestApp.settle(tester);

    await TestApp.scrollTo(tester, find.text('Xem tất cả'));
    await tester.tap(find.text('Xem tất cả'));
    await TestApp.settle(tester);
    expect(find.text('Đổi danh mục'), findsOneWidget);
    expect(find.text('Lưu'), findsNothing);
    // A tap picks: the sheet closes and the pick is saved, with no Save button.
    // The catch-all sits at the end of a long list.
    await tester.ensureVisible(find.text('Chưa rõ').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chưa rõ').last);
    await TestApp.settle(tester);
    expect(find.text('Đổi danh mục'), findsNothing);
    final List<TransactionRow> rows = (await tester.runAsync(() => app.db.select(app.db.ledgerTransactions).get()))!;

    expect(rows.single.categoryId, 'other');
    await app.close(tester);
  });
}
