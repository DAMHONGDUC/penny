import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText, Offset, Rect, Stack, Widget;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/router/glass_tab_bar.dart';
import 'package:penny/core/theme/app_style.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_floating_button.dart';
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:system_design/system_design.dart';

import '../helpers/test_app.dart';

void main() {
  group('picking the look', () {
    test('iOS 26 and later wear Liquid Glass', () {
      expect(AppLook.detect(isIos: true, osVersion: 'Version 26.1 (Build 23B74)'), AppStyle.glass);
      expect(AppLook.detect(isIos: true, osVersion: 'Version 27.0 (Build 24A434)'), AppStyle.glass);
    });

    test('older iOS and Android keep the classic look', () {
      expect(AppLook.detect(isIos: true, osVersion: 'Version 18.4 (Build 22E238)'), AppStyle.classic);
      expect(AppLook.detect(isIos: false, osVersion: 'Linux 6.1.25-android14'), AppStyle.classic);
    });

    test('a version string it cannot read means classic', () {
      expect(AppLook.iosMajor('unknown'), isNull);
      expect(AppLook.detect(isIos: true, osVersion: 'unknown'), AppStyle.classic);
    });
  });

  testWidgets('the classic look draws no glass', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    expect(find.byType(SDGlass), findsNothing);
    await app.close(tester);
  });

  testWidgets('Liquid Glass: the nav bar and buttons are glass, and adding a category still works', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, style: AppStyle.glass);

    expect(find.byType(SDGlass), findsWidgets);
    await app.open(tester, AppRoutes.categories);
    expect(find.ancestor(of: find.byType(AppFloatingButton).hitTestable(), matching: find.byType(SDGlass)), findsNothing);
    expect(find.descendant(of: find.byType(AppFloatingButton).hitTestable(), matching: find.byType(SDGlass)), findsOneWidget);
    await tester.tap(find.byType(AppFloatingButton).hitTestable());
    await TestApp.settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Cây cảnh');
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);
    await TestApp.scrollTo(tester, find.text('Cây cảnh'));
    expect(find.text('Cây cảnh'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('Liquid Glass tab bar: icon tabs with labels for screen readers, a tap or a drag opens a tab, scan in the middle', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, style: AppStyle.glass);
    final Finder bar = find.byType(GlassTabBar);
    final Finder searchButton = find.byWidgetPredicate((Widget w) => w is AppRoundButton && w.label == 'Tìm giao dịch');

    expect(bar, findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Giao dịch')), findsNothing);
    expect(find.descendant(of: bar, matching: find.bySemanticsLabel('Giao dịch')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.byType(GlassActionButton)), findsOneWidget);
    await tester.tap(find.descendant(of: bar, matching: find.bySemanticsLabel('Giao dịch')));
    await TestApp.settle(tester);
    // The Transactions tab: its header offers the search.
    expect(searchButton, findsOneWidget);

    final Rect area = tester.getRect(find.descendant(of: bar, matching: find.byType(Stack)).first);

    await tester.dragFrom(Offset(area.left + area.width * 0.3, area.center.dy), Offset(area.width * 0.6, 0));
    await TestApp.settle(tester);
    expect(find.text('Cài đặt'), findsWidgets);
    expect(searchButton, findsNothing);
    await app.close(tester);
  });
}
