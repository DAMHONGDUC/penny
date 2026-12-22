import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/theme/category_tone.dart';
import 'package:material_ui/material_ui.dart' show EditableText, Slider;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_floating_button.dart';

import '../helpers/test_app.dart';

void main() {
  /// Read once, not watched: a stream first opened inside runAsync keeps the database from closing.
  Future<List<MonthCategoryRow>> saved(WidgetTester tester, TestApp app) async => (await tester.runAsync(() => app.db.select(app.db.monthCategories).get()))!;

  testWidgets('a category added from Categories shows in the list', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    await tester.tap(find.byType(AppFloatingButton).hitTestable());
    await TestApp.settle(tester);

    await tester.enterText(find.byType(EditableText).first, 'Du lịch Đà Lạt');
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    // Back on Categories, whose add button is the floating plus.
    expect(find.byType(AppFloatingButton).hitTestable(), findsOneWidget);
    await TestApp.scrollTo(tester, find.text('Du lịch Đà Lạt'));
    expect(find.text('Du lịch Đà Lạt'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a suggestion fills the name and icon; a random colour picked in the sheet is saved over the default one', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, '${AppRoutes.addCategory}?${AppRoutes.kindParam}=expense');
    expect(find.byIcon(AppIcons.forCategory(AppIcons.defaultKey)), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Ăn trưa'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, 'Ăn trưa');
    // The icon and the colour are picked in a sheet, not on the form.
    expect(find.text('Ngẫu nhiên'), findsNothing);
    await tester.tap(find.text('Biểu tượng và màu'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Ngẫu nhiên'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    final List<MonthCategoryRow> month = await saved(tester, app);
    final MonthCategoryRow lunch = month.firstWhere((MonthCategoryRow x) => x.name == 'Ăn trưa');
    expect(lunch.iconKey, 'fastfood');
    expect(lunch.tone, isNot(CategoryTones.indexOf('fastfood')));
    await app.close(tester);
  });

  testWidgets('an icon picked in the sheet is saved; closing the sheet changes nothing', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, '${AppRoutes.addCategory}?${AppRoutes.kindParam}=expense');
    await tester.enterText(find.byType(EditableText).first, 'Mèo');

    for (final bool save in <bool>[true, false]) {
      await tester.tap(find.text('Biểu tượng và màu'));
      await TestApp.settle(tester);
      await tester.tap(find.byIcon(AppIcons.forCategory(save ? 'pets' : 'travel')).last);
      await tester.pumpAndSettle();
      await tester.tap(save ? find.widgetWithText(AppButton, 'Lưu').hitTestable() : find.byTooltip('Đóng').hitTestable().last);
      await TestApp.settle(tester);
    }
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    final List<MonthCategoryRow> month = await saved(tester, app);
    expect(month.firstWhere((MonthCategoryRow x) => x.name == 'Mèo').iconKey, 'pets');
    await app.close(tester);
  });

  testWidgets('any ARGB colour can be typed; a half-typed code says why it is not saved', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, '${AppRoutes.addCategory}?${AppRoutes.kindParam}=expense');
    await tester.enterText(find.byType(EditableText).first, 'Mèo');
    await tester.tap(find.text('Biểu tượng và màu'));
    await TestApp.settle(tester);
    await tester.tap(find.byIcon(AppIcons.customColor));
    await TestApp.settle(tester);

    await tester.enterText(find.byType(EditableText).last, '80ab');
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('Mã màu gồm 8 ký tự ARGB hoặc 6 ký tự RGB'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).last, '80ab12cd');
    await tester.pumpAndSettle();
    expect(tester.widgetList<Slider>(find.byType(Slider)).map((Slider s) => s.value), <double>[0x80, 0xAB, 0x12, 0xCD]);
    await tester.drag(find.byType(Slider).last, const Offset(1000, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText).last).controller.text, '80AB12FF');

    // The colour sheet, then the icon and colour sheet, then the form.
    for (int sheet = 0; sheet < 2; sheet++) {
      await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
      await TestApp.settle(tester);
    }
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    final List<MonthCategoryRow> month = await saved(tester, app);
    expect(month.firstWhere((MonthCategoryRow x) => x.name == 'Mèo').tone, 0x80AB12FF);
    await app.close(tester);
  });
}
