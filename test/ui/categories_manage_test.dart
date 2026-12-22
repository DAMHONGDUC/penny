import 'package:drift/drift.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/utils/month_utils.dart';
import 'package:penny/core/widgets/app_bottom_actions.dart';

import '../helpers/test_app.dart';

/// This month's shown expense categories, in order, read straight from the table.
Future<List<MonthCategoryRow>> _shown(WidgetTester tester, TestApp app) async => (await tester.runAsync(
      () => (app.db.select(app.db.monthCategories)
            ..where(($MonthCategoriesTable c) => c.monthKey.equals(MonthUtils.currentKey()) & c.kind.equals('expense') & c.hidden.equals(false))
            ..orderBy(<OrderingTerm Function($MonthCategoriesTable)>[($MonthCategoriesTable c) => OrderingTerm.asc(c.sortOrder)]))
          .get(),
    ))!;

/// Holds the tile named [from], checks it has grown, then drags it onto the tile named [to].
Future<void> _drag(WidgetTester tester, String from, String to) async {
  final Finder tile = find.bySemanticsLabel(from);
  final Offset a = tester.getCenter(tile);
  final Offset b = tester.getCenter(find.bySemanticsLabel(to));
  final double width = tester.getRect(tile).width;
  final TestGesture gesture = await tester.startGesture(a);

  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  expect(tester.getRect(tile).width, greaterThan(width));
  await gesture.moveTo(Offset.lerp(a, b, 0.5)!);
  await tester.pump();
  await gesture.moveTo(b);
  await tester.pump();
  await gesture.up();
  await TestApp.settle(tester);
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

  testWidgets('a tile\'s actions hide it, and a hidden tile\'s bring it back', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    expect(find.text('Sửa'), findsNothing);
    final List<MonthCategoryRow> before = await _shown(tester, app);

    await tester.tap(find.bySemanticsLabel(before[0].name));
    await TestApp.settle(tester);
    await tester.tap(find.text('Ẩn').hitTestable());
    await TestApp.settle(tester);
    expect((await _shown(tester, app)).map((MonthCategoryRow r) => r.id), isNot(contains(before[0].id)));

    await tester.tap(find.bySemanticsLabel('${before[0].name}, Đã ẩn'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Hiện').hitTestable());
    await TestApp.settle(tester);
    expect((await _shown(tester, app)).map((MonthCategoryRow r) => r.id), contains(before[0].id));
    await app.close(tester);
  });

  testWidgets('a held tile grows, moves where it is dropped, and can be moved again straight after', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);

    await _drag(tester, before[0].name, before[2].name);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[1].id, before[2].id, before[0].id]);

    await _drag(tester, before[0].name, before[1].name);
    expect((await _shown(tester, app)).take(3).map((MonthCategoryRow r) => r.id), <String>[before[0].id, before[1].id, before[2].id]);
    await app.close(tester);
  });

  testWidgets('while a tile is held over another place, the tiles between slide rather than jump', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final List<MonthCategoryRow> before = await _shown(tester, app);
    double left(int index) => tester.getCenter(find.bySemanticsLabel(before[index].name)).dx;
    final double first = left(0);
    final double second = left(1);
    final Offset to = tester.getCenter(find.bySemanticsLabel(before[1].name));
    final TestGesture gesture = await tester.startGesture(tester.getCenter(find.bySemanticsLabel(before[0].name)));

    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await gesture.moveTo(to);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(left(1), allOf(lessThan(second), greaterThan(first)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(left(1), moreOrLessEquals(first, epsilon: 0.5));

    await gesture.up();
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('"Khôi phục" sits in the app bar and asks first', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    final Finder restore = find.bySemanticsLabel('Khôi phục');
    expect(restore, findsOneWidget);
    expect(find.byType(AppBottomActions), findsNothing);

    await tester.tap(restore);
    await TestApp.settle(tester);
    expect(find.text('Hiện lại mọi danh mục và trả tên, biểu tượng mặc định.'), findsOneWidget);
    await tester.tap(find.text('Huỷ').hitTestable());
    await TestApp.settle(tester);
    await app.close(tester);
  });
}
