import 'package:flutter_test/flutter_test.dart';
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
    await tester.tap(find.text('Xem 1 giao dịch'));
    await TestApp.settle(tester);

    expect(find.text('Lương tháng'), findsOneWidget);
    expect(find.text('Phở bò'), findsNothing);
    expect(find.bySemanticsLabel('Bộ lọc, 1 đang bật'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Xoá lọc Thu'));
    await TestApp.settle(tester);
    expect(find.text('Phở bò'), findsOneWidget);
    await app.close(tester);
  });
}
