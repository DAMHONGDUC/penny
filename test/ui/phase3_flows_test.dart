import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/features/bills/providers.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../helpers/test_app.dart';

void main() {
  Future<String> addExpense(TestApp app, WidgetTester tester, {String note = 'Phở bò', int amount = 85000}) async => (await tester.runAsync(
        () => LocalTransactionRepository(app.db).add(
          TransactionDraft(
            kind: CategoryKind.expense,
            amount: amount,
            categoryId: 'food',
            categoryName: 'Ăn uống',
            categoryIcon: 'food',
            categoryRole: CategoryRole.spending,
            walletId: 'cash',
            note: note,
            occurredAt: DateTime.now(),
          ),
        ),
      ))!;

  testWidgets('Statistics with no data keeps the tab and picker and shows the empty state for every chart', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.tap(find.bySemanticsLabel('Thống kê'));
    await TestApp.settle(tester);
    for (final String chart in <String>['Tròn', 'Cột', 'Ngày', '6 tháng']) {
      await tester.tap(find.text(chart));
      await TestApp.settle(tester);
      expect(find.text('Chưa có khoản chi nào trong tháng này'), findsOneWidget, reason: chart);
    }
    await app.close(tester);
  });

  testWidgets('the chart picked on Statistics is kept for next time', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await addExpense(app, tester);
    await tester.tap(find.bySemanticsLabel('Thống kê'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Ngày'));
    await TestApp.settle(tester);
    expect(app.preferences.getString(PreferenceKeys.statsChart), 'daily');
    expect(find.bySemanticsLabel(RegExp('Chi theo ngày')), findsOneWidget);

    await tester.tap(find.text('Cột'));
    await TestApp.settle(tester);
    expect(find.text('Ăn uống'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('search finds a note without accents and opens its detail', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[billPhotosProvider.overrideWithValue(true)]);

    await addExpense(app, tester);
    await addExpense(app, tester, note: 'Taxi', amount: 120000);
    await app.open(tester, AppRoutes.search);
    await tester.enterText(find.byType(EditableText), 'pho');
    await TestApp.settle(tester);
    expect(find.textContaining('Phở bò'), findsOneWidget);
    expect(find.textContaining('Taxi'), findsNothing);

    await tester.tap(find.textContaining('Phở bò'));
    await TestApp.settle(tester);
    expect(find.text('Chi tiết'), findsOneWidget);
    // Adding a photo is a row in the body's bill card, not a bottom button.
    await TestApp.scrollTo(tester, find.text('Thêm ảnh'));
    expect(find.text('Thêm ảnh'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the bar\'s delete button removes it at once, with no confirm dialog', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final String id = await addExpense(app, tester);

    await app.open(tester, '${AppRoutes.transaction}?${AppRoutes.idParam}=$id');
    // Bill photos are off, so the body ends with the date card.
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await TestApp.settle(tester);
    expect(find.text('Thêm ảnh'), findsNothing);
    // Delete is the bar's own button; one tap deletes.
    await tester.tap(find.bySemanticsLabel('Xoá'));
    await TestApp.settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    final TransactionRecord? gone = await tester.runAsync<TransactionRecord?>(() => LocalTransactionRepository(app.db).get(id));

    expect(gone, isNull);
    await app.close(tester);
  });

  testWidgets('hiding a category marks it hidden on the manage screen', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    expect(find.text('ĐÃ ẨN'), findsNothing);

    // A tile's own actions hide it.
    await tester.tap(find.bySemanticsLabel('Ăn uống'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Ẩn').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('ĐÃ ẨN'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('export warns the file is not encrypted and says when the range is empty', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.export);
    expect(find.textContaining('không được mã hoá'), findsOneWidget);

    await tester.tap(find.text('Tháng trước'));
    await tester.tap(find.text('Xuất'));
    await TestApp.settle(tester);
    expect(find.text('Không có giao dịch trong khoảng này'), findsOneWidget);
    await app.close(tester);
  });
}
