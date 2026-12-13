import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/preference_keys.dart';
import '../db/app_database.dart';
import '../logging/app_logger.dart';
import '../theme/app_style.dart';

/// Opened by `AppBootstrap` before the first frame and injected as an override.
final Provider<SharedPreferences> preferencesProvider = Provider<SharedPreferences>(
  (Ref ref) => throw UnimplementedError('preferencesProvider is overridden in AppBootstrap'),
);

/// Liquid Glass on iOS 26 and later, the classic look elsewhere; read once, the OS cannot change under the app.
final Provider<AppStyle> appStyleProvider = Provider<AppStyle>((Ref ref) {
  final AppStyle style = AppLook.detect(isIos: Platform.isIOS, osVersion: Platform.operatingSystemVersion);

  AppLogger.info(LogFlow.startup, 'app style', <String, Object?>{'style': style.name, 'os': Platform.operatingSystemVersion});

  return style;
});

/// The sample-data switch in Settings; on, every screen reads the demo database instead.
final NotifierProvider<DemoDataController, bool> demoDataProvider = NotifierProvider<DemoDataController, bool>(DemoDataController.new);

/// Sample data is a debug-build aid: a release build always uses the real database, whatever was saved.
final class DemoDataController extends Notifier<bool> {
  @override
  bool build() => !kReleaseMode && (ref.read(preferencesProvider).getBool(PreferenceKeys.demoData) ?? false);

  Future<void> set(bool on) async {
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.demoData, on);
      state = on;
      AppLogger.info(LogFlow.settings, 'demo data', <String, Object?>{'on': on});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'demo data not saved', error, stackTrace, <String, Object?>{'on': on});
      rethrow;
    }
  }
}

/// Rebuilt when the demo switch flips; every repository watches it, so the whole app follows.
final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>((Ref ref) {
  final bool demo = ref.watch(demoDataProvider);
  final AppDatabase db = AppDatabase(name: demo ? AppDatabase.demoFileName : AppDatabase.fileName);

  ref.onDispose(db.close);

  return db;
});
