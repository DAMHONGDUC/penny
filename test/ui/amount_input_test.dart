import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_palette.dart';
import 'package:penny/core/widgets/app_amount_input.dart';
import 'package:penny/core/widgets/app_primitives.dart';

import '../helpers/test_app.dart';

void main() {
  // The amount field is the one inside the amount card; the title and description above it are fields too.
  Finder amountEditable() => find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText));

  bool amountFocused(WidgetTester tester) => tester.widget<EditableText>(amountEditable()).focusNode.hasFocus;

  /// The sign drawn before the figure, and its colour.
  Text signOf(WidgetTester tester, String sign) {
      return tester.widget<Text>(find.descendant(of: find.byType(AppAmountField), matching: find.text(sign)));
    }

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

  testWidgets('an expense shows a red minus up front, an income a green plus', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);
    final AppPalette palette = AppPalette.light;

    expect(signOf(tester, '−').style?.color, palette.expense);
    expect(tester.widget<EditableText>(amountEditable()).style.color, palette.expense);

    await tester.tap(find.text('Thu'));
    await TestApp.settle(tester);
    expect(find.descendant(of: find.byType(AppAmountField), matching: find.text('−')), findsNothing);
    expect(signOf(tester, '+').style?.color, palette.income);
    expect(tester.widget<EditableText>(amountEditable()).style.color, palette.income);

    await app.close(tester);
  });

  testWidgets('no cap caption shows, yet a keystroke past the cap is refused', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    expect(find.textContaining('Tối đa'), findsNothing);

    await tester.enterText(amountEditable(), '999999999');
    await tester.pump();
    expect(find.text('999.999.999'), findsOneWidget);

    await tester.enterText(amountEditable(), '9999999999');
    await tester.pump();
    expect(find.text('999.999.999'), findsOneWidget);
    // No red error line: the keystroke is simply refused.
    expect(find.byType(AppErrorLine), findsNothing);

    await app.close(tester);
  });

  testWidgets('the largest amount shows in full in the display field, never scrolled', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);

    await tester.enterText(amountEditable(), '999999999');
    await tester.pump();
    final RenderEditable editable = tester.renderObject<RenderEditable>(
      find.descendant(of: find.byType(AppAmountInput), matching: find.byWidgetPredicate((Widget w) => w.runtimeType.toString() == '_Editable')),
    );

    // The field is as wide as all of its text, so nothing hides past its edge.
    expect(editable.size.width, greaterThanOrEqualTo(editable.getMaxIntrinsicWidth(double.infinity) - 0.5));
    expect(tester.takeException(), isNull);

    await app.close(tester);
  });

  testWidgets('a new fixed bill\'s amount shows a yellow minus and refuses past the cap', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.fixedBill);
    final Finder row = find.byType(AppAmountField);
    final Finder editable = find.descendant(of: row, matching: find.byType(EditableText));

    await tester.ensureVisible(row);
    expect(tester.widget<Text>(find.descendant(of: row, matching: find.text('−'))).style?.color, AppPalette.light.fixedBill);

    await tester.enterText(editable, '999999999');
    await tester.pump();
    await tester.enterText(editable, '1000000000');
    await tester.pump();
    expect(find.descendant(of: row, matching: find.text('999.999.999')), findsOneWidget);

    await app.close(tester);
  });

  test('every kind carries the owner\'s sign and colour', () {
    const AppPalette palette = AppPalette.light;

    expect(AmountKind.expense.sign, '−');
    expect(AmountKind.fixedExpense.sign, '−');
    expect(AmountKind.income.sign, '+');
    expect(AmountKind.fixedIncome.sign, '+');
    expect(AmountKind.plain.sign, '');

    expect(AmountKind.expense.color(palette), palette.expense);
    expect(AmountKind.income.color(palette), palette.income);
    expect(AmountKind.fixedExpense.color(palette), palette.fixedBill);
    expect(AmountKind.fixedIncome.color(palette), palette.income);
    expect(AmountKind.plain.color(palette), isNull);

    expect(AmountKind.of(income: false), AmountKind.expense);
    expect(AmountKind.of(income: true), AmountKind.income);
    expect(AmountKind.of(income: false, fixed: true), AmountKind.fixedExpense);
    expect(AmountKind.of(income: true, fixed: true), AmountKind.fixedIncome);
  });
}
