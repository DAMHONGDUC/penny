import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:penny/core/router/app_routes.dart';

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
}
