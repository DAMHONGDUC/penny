import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_amount_input.dart';

import '../helpers/test_app.dart';

void main() {
  // The amount field is the one inside the amount card; the title and description above it are fields too.
  bool amountFocused(WidgetTester tester) =>
      tester.widget<EditableText>(find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText))).focusNode.hasFocus;

  testWidgets('tapping the card beside the figure or the currency suffix opens the amount', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(amountFocused(tester), isFalse);

    await tester.tap(find.text('đ'));
    await tester.pump();
    expect(amountFocused(tester), isTrue);

    await app.close(tester);
  });
}
