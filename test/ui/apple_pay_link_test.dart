import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, EditableText, MaterialPageRoute, Navigator, Scaffold;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/payment_methods/presentation/apple_pay_screen.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the Apple Pay link opens the add screen with the amount and the merchant filled in', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final Uri link = Uri(path: AppRoutes.add, queryParameters: <String, String>{AppRoutes.amountParam: '₫314.000', AppRoutes.noteParam: 'Siêu thị'});

    await app.open(tester, link.toString());
    final List<String> fields = tester.widgetList<EditableText>(find.byType(EditableText)).map((EditableText field) => field.controller.text).toList();

    expect(fields, contains('314.000'));
    expect(find.text('Siêu thị'), findsOneWidget);
    await app.close(tester);
  });

  for (final (String version, String own, String other) in <(String, String, String)>[
    ('Version 27.0 (Build 24A434)', 'Chọn Tự động hóa, kéo xuống rồi chọn Ví.', 'Bấm Tạo ngay bên dưới, rồi chọn Giao dịch (iOS 26: Ví).'),
    ('Version 18.6 (Build 22G86)', 'Bấm Tạo ngay bên dưới, rồi chọn Giao dịch (iOS 26: Ví).', 'Chọn Tự động hóa, kéo xuống rồi chọn Ví.'),
  ]) {
    testWidgets('the setup steps are the ones Shortcuts shows on $version', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester);

      await app.open(tester, AppRoutes.settings);
      unawaited(Navigator.of(tester.element(find.byType(Scaffold).last)).push(MaterialPageRoute<void>(builder: (BuildContext _) {
        return ApplePayScreen(osVersion: version);
      })));
      await TestApp.settle(tester);
      expect(find.text(own), findsOneWidget);
      expect(find.text(other), findsNothing);
      await app.close(tester);
    });
  }
}
