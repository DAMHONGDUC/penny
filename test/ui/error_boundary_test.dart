import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/settings/providers.dart';
import 'package:penny/features/wallets/presentation/wallets_screen.dart';
import 'package:penny/features/wallets/providers.dart';
import 'package:system_design/system_design.dart';

import '../helpers/test_app.dart';

const String _error = 'Chưa mở được phần này';
const String _switch = 'Gửi báo lỗi';

void main() {
  testWidgets('a screen that fails says so, and going back finds the app as it was', (WidgetTester tester) async {
    final ErrorWidgetBuilder before = ErrorWidget.builder;
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[defaultWalletProvider.overrideWithBuild((_, _) => throw StateError('broken'))]);

    SDErrorBoundary.install();
    try {
      await app.open(tester, AppRoutes.wallets);
      tester.takeException();
      expect(find.byType(WalletsScreen), findsNothing);
      expect(find.text(_error), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Quay lại').hitTestable());
      await TestApp.settle(tester);
      expect(find.text(_error), findsNothing);
    } finally {
      ErrorWidget.builder = before;
    }
    await app.close(tester);
  });

  Future<TestApp> openSettings(WidgetTester tester, Future<void> Function(bool enabled)? change) async {
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[crashReportSwitchProvider.overrideWithValue(change)]);

    app.container(tester).read(routerProvider).go(AppRoutes.settings);
    await TestApp.settle(tester);

    return app;
  }

  testWidgets('error reports are on until switched off, and a switch that fails stays on', (WidgetTester tester) async {
    final List<bool> sent = <bool>[];
    bool fails = true;
    final TestApp app = await openSettings(tester, (bool enabled) async {
      if (fails) throw StateError('refused');
      sent.add(enabled);
    });
    final Finder toggle = find.byWidgetPredicate((Widget w) => w is SDSwitch && w.semanticLabel == _switch);

    await TestApp.scrollTo(tester, toggle);
    expect(tester.widget<SDSwitch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await TestApp.settle(tester);
    expect(tester.widget<SDSwitch>(toggle).value, isTrue);
    expect(app.preferences.getBool(PreferenceKeys.crashReports), isNull);

    fails = false;
    await tester.tap(toggle);
    await TestApp.settle(tester);
    expect(sent, <bool>[false]);
    expect(tester.widget<SDSwitch>(toggle).value, isFalse);
    expect(app.preferences.getBool(PreferenceKeys.crashReports), isFalse);
    await app.close(tester);
  });

  testWidgets('a build without Firebase has no switch for error reports', (WidgetTester tester) async {
    final TestApp app = await openSettings(tester, null);

    expect(find.text(_switch, skipOffstage: false), findsNothing);
    await app.close(tester);
  });
}
