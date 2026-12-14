import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_amount_input.dart';
import 'package:penny/features/savings/presentation/savings_goal_screen.dart';
import 'package:penny/features/transactions/presentation/widgets/transaction_cards.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the monthly target is typed first, in the shared amount card, apart from the progress card', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.savings);
    final Finder amountCard = find.byType(TransactionAmountCard);
    final Finder progressTitle = find.textContaining('Tiết kiệm tháng');

    // Two cards: the target on top with its cap under the title, the month's progress below it.
    expect(amountCard, findsOneWidget);
    expect(find.descendant(of: amountCard, matching: find.text('Mục tiêu mỗi tháng')), findsOneWidget);
    expect(find.descendant(of: amountCard, matching: find.text('Tối đa 999.999.999đ')), findsOneWidget);
    expect(find.byType(AppAmountRow), findsNothing);
    expect(tester.getTopLeft(amountCard).dy, lessThan(tester.getTopLeft(progressTitle).dy));

    // A target is not a flow: no sign before it.
    expect(find.descendant(of: amountCard, matching: find.text('−')), findsNothing);
    expect(find.descendant(of: amountCard, matching: find.text('+')), findsNothing);

    await tester.enterText(find.descendant(of: find.byType(AppAmountInput), matching: find.byType(EditableText)), '2000000');
    await tester.pump(SavingsGoalScreen.typingPause);
    await TestApp.settle(tester);
    expect(find.textContaining('/ 2.000.000'), findsOneWidget);

    await app.close(tester);
  });
}
