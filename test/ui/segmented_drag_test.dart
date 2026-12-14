import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_controls.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';

import '../helpers/test_app.dart';

void main() {
  CategoryKind selected(WidgetTester tester) => tester.widget<AppSegmented<CategoryKind>>(find.byType(AppSegmented<CategoryKind>)).selected;

  testWidgets('sliding a finger along the Chi / Thu switch picks the segment it ends on, and back', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);
    expect(selected(tester), CategoryKind.expense);

    final Offset chi = tester.getCenter(find.text('Chi'));
    final Offset thu = tester.getCenter(find.text('Thu'));
    await tester.dragFrom(chi, thu - chi);
    await tester.pumpAndSettle();
    expect(selected(tester), CategoryKind.income);

    await tester.dragFrom(thu, chi - thu);
    await tester.pumpAndSettle();
    expect(selected(tester), CategoryKind.expense);

    await app.close(tester);
  });

  testWidgets('the thumb follows the finger mid-drag and settles on a segment when it lets go', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);
    final Finder thumb = find.descendant(of: find.byType(AppSegmented<CategoryKind>), matching: find.byType(AnimatedPositioned));
    final Offset chi = tester.getCenter(find.text('Chi'));
    final Offset thu = tester.getCenter(find.text('Thu'));
    final Rect atChi = tester.getRect(thumb);

    final TestGesture finger = await tester.startGesture(chi);
    await finger.moveBy(Offset((thu.dx - chi.dx) / 2, 0));
    await tester.pump();
    final Rect midway = tester.getRect(thumb);
    expect(midway.center.dx, greaterThan(atChi.center.dx + 4));
    expect(midway.center.dx, lessThan(thu.dx));

    await finger.moveTo(thu);
    await finger.up();
    await tester.pumpAndSettle();
    expect(selected(tester), CategoryKind.income);
    expect(tester.getRect(thumb).center.dx, moreOrLessEquals(tester.getCenter(find.ancestor(of: find.text('Thu'), matching: find.byType(Container)).first).dx, epsilon: 1));

    await app.close(tester);
  });

  testWidgets('every option of a switch is as wide as the others, a short label included', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.wallets);
    double width(String label) => tester.getSize(find.ancestor(of: find.text(label).first, matching: find.byType(Container)).first).width;

    expect(width('Ví'), moreOrLessEquals(width('Ngân hàng')));
    expect(width('Tín dụng'), moreOrLessEquals(width('Ngân hàng')));
    // Banks first, then Ví, then the credit lines.
    expect(tester.getCenter(find.text('Ngân hàng').first).dx, lessThan(tester.getCenter(find.text('Ví').first).dx));
    expect(tester.getCenter(find.text('Ví').first).dx, lessThan(tester.getCenter(find.text('Tín dụng').first).dx));

    await app.close(tester);
  });
}
