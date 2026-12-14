import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_button.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a credit card added from Nguồn tiền shows with what it owes, and its page offers Trả thẻ', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    await tester.tap(find.widgetWithText(AppButton, 'Thêm nguồn').hitTestable());
    await TestApp.settle(tester);

    await tester.tap(find.text('Thẻ tín dụng'));
    await TestApp.settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Visa Techcombank');
    await tester.enterText(find.byType(EditableText).last, '3200000');
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);

    // The new card joins the credit lines, at the bottom of the list.
    await TestApp.scrollTo(tester, find.text('Visa Techcombank'));
    expect(find.text('Visa Techcombank'), findsOneWidget);
    expect(find.textContaining('3.200.000'), findsOneWidget);

    await tester.tap(find.text('Visa Techcombank'));
    await TestApp.settle(tester);
    expect(find.widgetWithText(AppButton, 'Trả thẻ'), findsOneWidget);
    expect(find.text('Chưa có lần trả thẻ nào'), findsOneWidget);
    await app.close(tester);
  });
}
