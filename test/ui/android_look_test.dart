import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show NavigationBar;
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_floating_button.dart';

import '../helpers/test_app.dart';

/// Android wears Material's shapes and leaves the iPhone's words out.
void main() {
  Future<TestApp> pump(WidgetTester tester, {bool android = true}) =>
      TestApp.pump(tester, language: 'en', overrides: [androidLookProvider.overrideWithValue(android)]);

  testWidgets('the bar has labels, and its middle opens the quick note', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);
    await tester.tap(find.text('Quick note'));
    await TestApp.settle(tester);
    expect(find.byIcon(AppIcons.backAndroid), findsOneWidget);
    expect(find.byIcon(AppIcons.back), findsNothing);
    await app.close(tester);
  });

  testWidgets('back on another tab goes to the first tab before leaving the app', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Transactions')));
    await TestApp.settle(tester);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 1);
    expect(find.byType(AppFloatingButton), findsOneWidget);
    await tester.binding.handlePopRoute();
    await TestApp.settle(tester);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    await app.close(tester);
  });

  testWidgets('settings show nothing about the iPhone', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    await tester.tap(find.text('Settings'));
    await TestApp.settle(tester);
    expect(find.text('Sign in'), findsOneWidget);
    await tester.drag(find.text('Payment methods'), const Offset(0, -500));
    await TestApp.settle(tester);
    expect(find.text('Lock with fingerprint or PIN'), findsOneWidget);
    expect(find.textContaining('iPhone'), findsNothing);
    expect(find.textContaining('Face ID'), findsNothing);
    await app.close(tester);
  });

  testWidgets('sign-in offers Google only: Apple is for the iPhone', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    await app.open(tester, AppRoutes.signIn);
    expect(find.byType(AppSocialButton), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('Apple'), findsNothing);
    await app.close(tester);
  });

  testWidgets('a receipt picture can settle a pending payment', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    await app.open(tester, AppRoutes.pending);
    expect(find.text('Match a receipt'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the iPhone keeps its own bar and arrow', (WidgetTester tester) async {
    final TestApp app = await pump(tester, android: false);

    expect(find.byType(NavigationBar), findsNothing);
    await app.close(tester);
  });
}
