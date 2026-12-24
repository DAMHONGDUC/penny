import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_presenters.dart';
import 'package:penny/features/settings/presentation/settings_screen.dart';

import '../helpers/test_app.dart';

void main() {
  const MethodChannel channel = MethodChannel('penny/sound');
  final List<Object?> played = <Object?>[];

  setUp(() {
    played.clear();
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      played.add(call.arguments);

      return null;
    });
  });
  tearDown(() => TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  Future<TestApp> settings(WidgetTester tester, [Map<String, Object> preferences = const <String, Object>{}]) async {
    final TestApp app = await TestApp.pump(tester, preferences: preferences);

    await app.open(tester, AppRoutes.settings);
    await TestApp.scrollTo(tester, find.text('Âm thông báo'));

    return app;
  }

  Future<void> pick(WidgetTester tester, String label) async {
    await tester.tap(find.text('Âm thông báo'));
    await TestApp.settle(tester);
    await tester.tap(find.text(label).last);
    await TestApp.settle(tester);
  }

  void notice(WidgetTester tester) => const AppNotice(message: 'x', kind: AppNoticeKind.error).show(tester.element(find.byType(SettingsScreen)));

  testWidgets('the lightest set until one is picked, which is then heard, saved and used', (WidgetTester tester) async {
    final TestApp app = await settings(tester);

    expect(find.text('Nhẹ'), findsOneWidget);
    notice(tester);
    await TestApp.settle(tester);
    expect(played, <String>['assets/sounds/air_error.wav']);
    await tester.pump(const Duration(seconds: 6));
    played.clear();

    await pick(tester, 'Giọt nước');
    expect(played, <String>['assets/sounds/drop_success.wav']);
    expect(app.preferences.getString(PreferenceKeys.noticeSound), 'drop');
    notice(tester);
    await TestApp.settle(tester);
    expect(played.last, 'assets/sounds/drop_error.wav');
    await tester.pump(const Duration(seconds: 6));
    await app.close(tester);
  });

  testWidgets('off plays nothing, picking it or on a notice', (WidgetTester tester) async {
    final TestApp app = await settings(tester, <String, Object>{PreferenceKeys.noticeSound: 'chime'});

    expect(find.text('Chuông nhỏ'), findsOneWidget);
    await pick(tester, 'Tắt');
    notice(tester);
    await TestApp.settle(tester);
    expect(played, isEmpty);
    await tester.pump(const Duration(seconds: 6));
    await app.close(tester);
  });
}
