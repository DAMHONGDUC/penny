import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_style.dart';
import 'package:penny/core/widgets/app_floating_button.dart';
import 'package:penny/features/transactions/presentation/add_transaction_screen.dart';

import '../helpers/test_app.dart';

void main() {
  for (final AppStyle style in AppStyle.values) {
    testWidgets('the plus on Transactions opens manual entry (${style.name})', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester, style: style);

      await app.open(tester, AppRoutes.transactions);
      expect(find.byType(AppFloatingButton), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Thêm'));
      await TestApp.settle(tester);
      expect(find.byType(AddTransactionScreen), findsOneWidget);
      // QR sits on the add screen's top bar; the camera is hidden while bill photos are off.
      expect(find.bySemanticsLabel('Chụp hoá đơn'), findsNothing);
      expect(find.bySemanticsLabel('Quét QR'), findsOneWidget);
      await app.close(tester);
    });
  }
}
