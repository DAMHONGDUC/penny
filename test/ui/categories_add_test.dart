import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_button.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a category added from Categories shows in the list', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    await tester.enterText(find.byType(EditableText).first, 'Du lịch Đà Lạt');
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable());
    await TestApp.settle(tester);

    expect(find.widgetWithText(AppButton, 'Thêm danh mục').hitTestable(), findsOneWidget);
    await TestApp.scrollTo(tester, find.text('Du lịch Đà Lạt'));
    expect(find.text('Du lịch Đà Lạt'), findsOneWidget);
    await app.close(tester);
  });
}
