import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/theme/app_style.dart';
import 'package:penny/app.dart';
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/notifications/providers.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/permissions/providers.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/widgets/app_presenters.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_notifications.dart';
import 'fake_permissions.dart';
import 'test_database.dart';

/// The whole app on an in-memory database, past the storage choice, in Vietnamese unless [language] says otherwise.
final class TestApp {
  TestApp._(this.db, this.notifications, this.preferences);

  final FakePermissionGateway permissions = FakePermissionGateway();

  final AppDatabase db;
  final FakeNotificationGateway notifications;
  final SharedPreferences preferences;

  static Future<TestApp> pump(
    WidgetTester tester, {
    String language = 'vi',
    Map<String, Object> preferences = const <String, Object>{},
    AppStyle style = AppStyle.classic,
    List<Override> overrides = const <Override>[],
    Map<AppPermission, PermissionState> permissions = const <AppPermission, PermissionState>{},
  }) async {
    tester.view
      ..physicalSize = PennyApp.designSize * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('vi');
    SharedPreferences.setMockInitialValues(<String, Object>{PreferenceKeys.onboarded: true, PreferenceKeys.language: language, ...preferences});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final TestApp app = TestApp._(TestDatabase.open(), FakeNotificationGateway(), prefs);

    app.permissions.states.addAll(permissions);
    await TestDatabase.dropStarterBills(app.db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          preferencesProvider.overrideWithValue(prefs),
          appStyleProvider.overrideWithValue(style),
          databaseProvider.overrideWithValue(app.db),
          notificationGatewayProvider.overrideWithValue(app.notifications),
          permissionGatewayProvider.overrideWithValue(app.permissions),
          ...overrides,
        ],
        child: const PennyApp(),
      ),
    );
    await settle(tester);

    return app;
  }

  /// The app's own fonts, for a test that measures text: the test font draws every letter as a square.
  static Future<void> loadFonts(WidgetTester tester) async {
    await tester.runAsync(() async {
      final List<Object?> families = json.decode(await rootBundle.loadString('FontManifest.json')) as List<Object?>;

      for (final Map<String, Object?> family in families.cast<Map<String, Object?>>()) {
        final FontLoader loader = FontLoader(family['family']! as String);

        for (final Map<String, Object?> font in (family['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
          loader.addFont(rootBundle.load(font['asset']! as String));
        }
        await loader.load();
      }
    });
  }

  /// Drift answers on real async gaps, so frames alone never settle a query.
  static Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
  }

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(PennyApp)));

  /// Pushes [location] the way a tap would; the push only completes when the page pops, so it is not awaited.
  Future<void> open(WidgetTester tester, String location, {Object? extra}) async {
    unawaited(container(tester).read(routerProvider).push<Object?>(location, extra: extra));
    await settle(tester);
  }

  /// Scrolls the scroll view on screen (not one kept offstage by the tab shell) until [finder] shows.
  static Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).hitTestable().first, maxScrolls: 20);
    await tester.pumpAndSettle();
  }

  /// Unmounts first so no stream query outlives the database.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    // Lets a notice still on screen time out first.
    await tester.pump(AppNotice.visibleFor);
    final Future<void> closing = db.close();

    // Drift finishes closing on fake-time timers, so time has to move while it closes.
    await tester.pump(const Duration(seconds: 1));
    await closing;
  }
}
