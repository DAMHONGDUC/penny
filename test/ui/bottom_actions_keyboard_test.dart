import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_button.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a screen keeps its bottom actions behind the keyboard, and gets them back when it closes', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.addCategory);
    final Finder add = find.widgetWithText(AppButton, 'Thêm danh mục');
    final double restingTop = tester.getTopLeft(add).dy;

    // A keyboard taller than the bar: nothing of it shows above the keyboard.
    tester.view.viewInsets = FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
    await TestApp.settle(tester);
    expect(add.hitTestable(), findsNothing);

    tester.view.resetViewInsets();
    await TestApp.settle(tester);
    expect(tester.getTopLeft(add).dy, restingTop);
    expect(add.hitTestable(), findsOneWidget);
    await app.close(tester);
  });
}
