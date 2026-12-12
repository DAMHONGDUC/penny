import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('Hình thức thanh toán: Apple Pay asks for setup until its shortcut opens Penny, test runs do not count', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final Uri sample = Uri(path: AppRoutes.add, queryParameters: <String, String>{AppRoutes.amountParam: '₫1.000', AppRoutes.sampleParam: '1'});
    final Uri link = Uri(path: AppRoutes.add, queryParameters: <String, String>{AppRoutes.amountParam: '₫1.000', AppRoutes.noteParam: 'Siêu thị'});

    await tester.tap(find.text('Thanh toán'));
    await TestApp.settle(tester);
    expect(find.text('Cần cài đặt'), findsOneWidget);
    expect(find.text('Sẵn sàng'), findsWidgets);
    expect(find.text('QR thanh toán, chuyển khoản'), findsOneWidget);

    await app.open(tester, sample.toString());
    await app.open(tester, AppRoutes.paymentMethods);
    expect(find.text('Cần cài đặt'), findsOneWidget);

    await app.open(tester, link.toString());
    await app.open(tester, AppRoutes.paymentMethods);
    expect(find.text('Cần cài đặt'), findsNothing);
    expect(find.text('Sẵn sàng'), findsNWidgets(3));
    expect(find.text('Cài đặt'), findsNothing);
    await app.close(tester);
  });
}
