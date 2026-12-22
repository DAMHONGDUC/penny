import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/transactions/presentation/transactions_screen.dart';
import 'package:penny/features/transactions/presentation/widgets/balance_card.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a tap on the balance card opens the Transactions tab', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    expect(find.byType(BalanceCard), findsOneWidget);

    await tester.tap(find.byType(BalanceCard));
    await TestApp.settle(tester);

    expect(find.byType(TransactionsScreen), findsOneWidget);
    await app.close(tester);
  });
}
