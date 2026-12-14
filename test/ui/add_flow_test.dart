import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_amount_input.dart';
import 'package:penny/core/widgets/app_button.dart';

import '../helpers/test_app.dart';

void main() {
  Finder amountEditable() => find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText));

  bool amountFocused(WidgetTester tester) => tester.widget<EditableText>(amountEditable()).focusNode.hasFocus;

  testWidgets('a pick from a sheet closes it and leaves the typed field unfocused', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    await tester.tap(amountEditable());
    await tester.pump();
    expect(amountFocused(tester), isTrue);

    await tester.tap(find.text('Tiền mặt').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('Đổi nguồn tiền'), findsOneWidget);
    await tester.tap(find.text('MoMo').hitTestable());
    await TestApp.settle(tester);

    expect(find.text('Đổi nguồn tiền'), findsNothing);
    expect(amountFocused(tester), isFalse);
    await app.close(tester);
  });

  testWidgets('a saved transaction opens its detail in place of the add screen', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    await tester.enterText(amountEditable(), '50000');
    await tester.tap(find.text('Ăn uống').hitTestable().first);
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);

    expect(find.text('Chi tiết'), findsOneWidget);
    expect(find.textContaining('50.000'), findsWidgets);
    await app.close(tester);
  });
}
