import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_bottom_actions.dart';
import 'package:penny/core/widgets/app_floating_button.dart';
import 'package:penny/features/transactions/presentation/add_transaction_screen.dart';

import '../helpers/test_app.dart';

void main() {
  for (final (String route, String label) in <(String, String)>[
    (AppRoutes.fixedBills, 'Thêm khoản chi cố định'),
    (AppRoutes.wallets, 'Thêm nguồn'),
    (AppRoutes.categories, 'Thêm danh mục'),
    (AppRoutes.savings, 'Thêm tiết kiệm'),
    (AppRoutes.savingsOf('invest'), 'Thêm đầu tư'),
  ]) {
    testWidgets('$route adds with the floating plus, not a bottom button', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester);

      await app.open(tester, route);
      final Finder plus = find.byType(AppFloatingButton).hitTestable();
      expect(plus, findsOneWidget);
      expect(tester.widget<AppFloatingButton>(plus).label, label);
      expect(find.byType(AppBottomActions), findsNothing);

      await tester.tap(plus);
      await TestApp.settle(tester);
      expect(plus, findsNothing);
      await app.close(tester);
    });
  }

  testWidgets('Home keeps its add tile in the quick row, with no floating plus', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    expect(find.byType(AppFloatingButton).hitTestable(), findsNothing);
    await tester.tap(find.text('Thêm').hitTestable());
    await TestApp.settle(tester);
    expect(find.byType(AddTransactionScreen), findsOneWidget);
    await app.close(tester);
  });
}
