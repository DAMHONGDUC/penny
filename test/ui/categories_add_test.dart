import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/theme/category_tone.dart';
import 'package:penny/core/utils/month_utils.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/categories/providers.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_floating_button.dart';

import '../helpers/test_app.dart';

void main() {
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

  testWidgets('a suggestion fills the new category with its name and icon; plain tag is the default icon', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, '${AppRoutes.addCategory}?${AppRoutes.kindParam}=expense');
    final ProviderContainer c = app.container(tester);
    expect(find.byIcon(AppIcons.forCategory(AppIcons.defaultKey)), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Nhà hàng'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, 'Nhà hàng');
    await tester.tap(find.text('Ngẫu nhiên'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    final List<Category> month = (await tester.runAsync(() => c.read(categoryRepositoryProvider).watchMonth(MonthUtils.currentKey(), CategoryKind.expense).first))!;
    final Category restaurant = month.firstWhere((Category x) => x.name == 'Nhà hàng');
    expect(restaurant.iconKey, 'restaurant');
    expect(restaurant.tone, isNot(CategoryTones.indexOf('restaurant')));
    await app.close(tester);
  });
}
