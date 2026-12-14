import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText, Element, Rect;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_bottom_actions.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_controls.dart';
import 'package:penny/features/budget/providers.dart';
import 'package:penny/features/transactions/presentation/widgets/transaction_cards.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('Ngân sách ngày uses the shared amount card, its ready amounts as chips inside it', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.budget);
    final Finder card = find.byType(TransactionAmountCard);
    expect(card, findsOneWidget);
    // The cap beside the title, outside the card, as on every amount.
    expect(find.text('Tối đa 999.999.999đ'), findsOneWidget);
    for (final String chip in <String>['200k', '300k', '500k', '1 tr']) {
      expect(find.descendant(of: card, matching: find.widgetWithText(AppChoiceChip, chip)), findsOneWidget);
    }

    await tester.tap(find.text('500k'));
    await TestApp.settle(tester);
    expect(tester.widget<EditableText>(find.descendant(of: card, matching: find.byType(EditableText))).controller.text, '500.000');
    expect(app.container(tester).read(budgetSettingsProvider).value?.dailyAmount, 500000);
    expect(tester.widget<AppChoiceChip>(find.widgetWithText(AppChoiceChip, '500k')).selected, isTrue);
    // Picking one keeps the chips on one line, each the same width.
    final List<Rect> chips = <Rect>[for (final Element chip in find.byType(AppChoiceChip).evaluate()) tester.getRect(find.byWidget(chip.widget))];
    expect(chips.map((Rect r) => r.top).toSet(), hasLength(1));
    expect(chips.map((Rect r) => r.width.round()).toSet(), hasLength(1));
    // With a budget set, removing it is the red button in the bottom actions.
    final Finder off = find.descendant(of: find.byType(AppBottomActions), matching: find.widgetWithText(AppButton, 'Xoá ngân sách ngày'));
    expect(off, findsOneWidget);
    expect(tester.widget<AppButton>(off).variant, AppButtonVariant.danger);
    await tester.tap(off);
    await TestApp.settle(tester);
    expect(find.byType(AppBottomActions), findsNothing);
    await app.close(tester);
  });
}
