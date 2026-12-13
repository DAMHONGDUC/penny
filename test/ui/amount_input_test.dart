import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';

import '../helpers/test_app.dart';

void main() {
  bool amountFocused(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText).first).focusNode.hasFocus;

  testWidgets('tapping the SỐ TIỀN label or the currency suffix opens the amount', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(amountFocused(tester), isFalse);

    await tester.tap(find.text('SỐ TIỀN'));
    await tester.pump();
    expect(amountFocused(tester), isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text('đ'));
    await tester.pump();
    expect(amountFocused(tester), isTrue);

    await app.close(tester);
  });
}
