import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../constants/preference_keys.dart';
import '../firebase/firebase_boot.dart';
import '../logging/app_logger.dart';
import '../logging/crash_reporter.dart';
import '../platform/os_backup.dart';
import 'core_providers.dart';

/// Startup as separately guarded steps; crash reporting first, and only preferences may stop it.
final class AppBootstrap {
  static const String fontLicenceAsset = 'assets/fonts/OFL.txt';

  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    _guard('crash reporter', () => AppLogger.attach(const NoopCrashReporter()));
    _guard('error hooks', _hookErrors);
    _guard('font licence', _registerFontLicence);
    await _guardAsync('date symbols', () => initializeDateFormatting('vi'));

    final SharedPreferences preferences;

    try {
      preferences = await SharedPreferences.getInstance();
    } catch (error, stackTrace) {
      // Every gate reads preferences; without them there is no safe first screen.
      AppLogger.error(LogFlow.startup, 'preferences failed', error, stackTrace);
      rethrow;
    }
    // Re-applied each launch: the folder flag can be lost when iOS restores or moves the container.
    await _guardAsync('os backup', () => OsBackup.setIncluded(preferences.getBool(PreferenceKeys.osBackup) ?? false));

    final bool cloudReady = await FirebaseBoot.start();

    AppLogger.info(LogFlow.startup, 'ready', <String, Object?>{'cloudReady': cloudReady});
    runApp(
      ProviderScope(
        overrides: <Override>[preferencesProvider.overrideWithValue(preferences), cloudReadyProvider.overrideWithValue(cloudReady)],
        child: const PennyApp(),
      ),
    );
  }

  /// Be Vietnam Pro ships under the SIL OFL, which asks for its licence to travel with the font.
  static void _registerFontLicence() {
    LicenseRegistry.addLicense(() async* {
      final String text = await rootBundle.loadString(fontLicenceAsset);

      yield LicenseEntryWithLineBreaks(<String>['Be Vietnam Pro'], text);
    });
  }

  static void _hookErrors() {
    FlutterError.onError = (FlutterErrorDetails details) {
      AppLogger.error(LogFlow.startup, 'flutter error', details.exception, details.stack ?? StackTrace.current, <String, Object?>{
        'library': details.library,
      });
    };
    PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
      AppLogger.error(LogFlow.startup, 'uncaught error', error, stackTrace);

      return true;
    };
  }

  static void _guard(String step, VoidCallback body) {
    try {
      body();
      AppLogger.info(LogFlow.startup, step);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, '$step failed', error, stackTrace);
    }
  }

  static Future<void> _guardAsync(String step, Future<void> Function() body) async {
    try {
      await body();
      AppLogger.info(LogFlow.startup, step);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, '$step failed', error, stackTrace);
    }
  }
}
