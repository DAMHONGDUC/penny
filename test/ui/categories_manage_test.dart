import 'package:drift/drift.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/utils/month_utils.dart';
import 'package:penny/core/widgets/app_bottom_actions.dart';
import 'package:penny/core/widgets/app_button.dart';

import '../helpers/test_app.dart';

/// This month's shown expense categories, in order, read straight from the table.
Future<List<MonthCategoryRow>> _shown(WidgetTester tester, TestApp app) async => (await tester.runAsync(
      () => (app.db.select(app.db.monthCategories)
            ..where(($MonthCategoriesTable c) => c.monthKey.equals(MonthUtils.currentKey()) & c.kind.equals('expense') & c.hidden.equals(false))
            ..orderBy(<OrderingTerm Function($MonthCategoriesTable)>[($MonthCategoriesTable c) => OrderingTerm.asc(c.sortOrder)]))
          .get(),
    ))!;

/// Edit mode wiggles forever, so frames are pumped for a fixed time instead of settled.
Future<void> _pumpFor(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a tapped tile opens its actions; "Chuyển ra sau" moves it one place later', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);

    await tester.tap(find.bySemanticsLabel(before[0].name));
    await TestApp.settle(tester);
    expect(find.text('Đổi tên'), findsOneWidget);
    expect(find.text('Chuyển lên trước'), findsNothing);

    await tester.tap(find.text('Chuyển ra sau'));
    await TestApp.settle(tester);

    expect((await _shown(tester, app)).take(2).map((MonthCategoryRow r) => r.id), <String>[before[1].id, before[0].id]);
    await app.close(tester);
  });

  testWidgets('Sửa enters edit mode; its minus hides a category and the plus under "Đã ẩn" brings it back', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);

    await tester.tap(find.text('Sửa'));
    await _pumpFor(tester);
    expect(find.text('Xong'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Ẩn').first);
    await _pumpFor(tester);
    expect((await _shown(tester, app)).map((MonthCategoryRow r) => r.id), isNot(contains(before[0].id)));
    expect(find.text('ĐÃ ẨN'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Hiện').first);
    await _pumpFor(tester);
    expect((await _shown(tester, app)).map((MonthCategoryRow r) => r.id), contains(before[0].id));

    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('holding a tile enters edit mode, and dragging it over another puts it there', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);
    final Offset from = tester.getCenter(find.bySemanticsLabel(before[0].name));
    final Offset to = tester.getCenter(find.bySemanticsLabel(before[2].name));

    final TestGesture drag = await tester.startGesture(from);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await drag.moveTo(Offset.lerp(from, to, 0.5)!);
    await tester.pump();
    await drag.moveTo(to);
    await tester.pump();
    await drag.up();
    await _pumpFor(tester);

    expect(find.text('Xong'), findsOneWidget);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[1].id, before[2].id, before[0].id]);

    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('after Sửa a tile moves without holding, and a second drag works after the first', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);

    await tester.tap(find.text('Sửa'));
    await _pumpFor(tester);

    Future<void> drag(String from, String to) async {
      final Offset a = tester.getCenter(find.bySemanticsLabel(from));
      final Offset b = tester.getCenter(find.bySemanticsLabel(to));
      final TestGesture gesture = await tester.startGesture(a);

      await gesture.moveTo(Offset.lerp(a, b, 0.5)!);
      await tester.pump();
      await gesture.moveTo(b);
      await tester.pump();
      await gesture.up();
      await _pumpFor(tester);
    }

    await drag(before[0].name, before[2].name);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[1].id, before[2].id, before[0].id]);

    await drag(before[0].name, before[1].name);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[0].id, before[1].id, before[2].id]);

    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('a tile held into edit mode can be dragged again straight after', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);
    Offset at(String name) => tester.getCenter(find.bySemanticsLabel(name));

    final TestGesture hold = await tester.startGesture(at(before[0].name));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await hold.moveTo(at(before[1].name));
    await tester.pump();
    await hold.moveTo(at(before[2].name));
    await tester.pump();
    await hold.up();
    await _pumpFor(tester);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[1].id, before[2].id, before[0].id]);

    final Offset a = at(before[0].name);
    final Offset b = at(before[1].name);
    final TestGesture again = await tester.startGesture(a);
    await again.moveTo(Offset.lerp(a, b, 0.5)!);
    await tester.pump();
    await again.moveTo(b);
    await tester.pump();
    await again.up();
    await _pumpFor(tester);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[0].id, before[1].id, before[2].id]);

    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('"Khôi phục" sits in the bottom actions beside "Thêm", and leaves while editing', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final Finder restore = find.descendant(of: find.byType(AppBottomActions), matching: find.widgetWithText(AppButton, 'Khôi phục'));
    expect(restore, findsOneWidget);
    expect(find.descendant(of: find.byType(AppBottomActions), matching: find.widgetWithText(AppButton, 'Thêm')), findsOneWidget);

    await tester.tap(restore);
    await TestApp.settle(tester);
    expect(find.text('Hiện lại mọi danh mục và trả tên, biểu tượng mặc định.'), findsOneWidget);
    await tester.tap(find.text('Huỷ').hitTestable());
    await TestApp.settle(tester);

    await tester.tap(find.text('Sửa'));
    await _pumpFor(tester);
    expect(restore, findsNothing);
    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    await app.close(tester);
  });
}
