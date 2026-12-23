import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/budget/presentation/budget_screen.dart';
import 'package:penny/features/transactions/presentation/add_transaction_screen.dart';
import 'package:penny/features/transactions/presentation/home_screen.dart';

import '../helpers/test_app.dart';

void main() {
  /// A tap on the home screen widget, the way the system hands its link to the running app.
  Future<void> tapWidget(WidgetTester tester, String link) async {
    final ByteData message = const JSONMethodCodec().encodeMethodCall(MethodCall('pushRouteInformation', <String, Object?>{'location': link, 'state': null}));

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage('flutter/navigation', message, (ByteData? _) {});
    await TestApp.settle(tester);
  }

  testWidgets('a tap on the widget while another screen is open goes Home', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    for (final String link in <String>['penny://app/', 'penny://app']) {
      await app.open(tester, AppRoutes.budget);
      expect(find.byType(BudgetScreen), findsOneWidget);
      await tapWidget(tester, link);

      expect(find.textContaining('no routes'), findsNothing);
      expect(find.byType(BudgetScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    }
    await app.close(tester);
  });

  testWidgets('a widget button opens its screen over another one', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.budget);
    await tapWidget(tester, 'penny://app/add');

    expect(find.byType(AddTransactionScreen), findsOneWidget);
    await app.close(tester);
  });
}
