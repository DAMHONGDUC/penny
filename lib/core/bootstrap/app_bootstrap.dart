import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_design/system_design.dart' show SDErrorBoundary;

import '../../app.dart';
import '../constants/preference_keys.dart';
import '../firebase/crashlytics_reporter.dart';
import '../firebase/firebase_boot.dart';
import '../logging/app_logger.dart';
import '../platform/os_backup.dart';
import 'core_providers.dart';

/// Startup as separately guarded steps; crash reporting first, and only preferences may stop it.
final class AppBootstrap {
  /// Licences that ask to travel with the app: the font, and the projects the text core's rules and tables follow.
  static const Map<String, String> licenceAssets = <String, String>{
    'Be Vietnam Pro': 'assets/fonts/OFL.txt',
    'Duckling': 'assets/licenses/duckling.txt',
    'chrono': 'assets/licenses/chrono.txt',
    'NeMo text processing': 'assets/licenses/nemo_text_processing.txt',
    'vietnormalizer': 'assets/licenses/vietnormalizer.txt',
  };

  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    _guard('errorHooks', _hookErrors);
    _guard('errorBoundary', SDErrorBoundary.install);
    _guard('licences', _registerLicences);
    await _guardAsync('dateSymbols', () => initializeDateFormatting('vi'));

    final SharedPreferences preferences;

    try {
      preferences = await SharedPreferences.getInstance();
    } catch (error, stackTrace) {
      // Every gate reads preferences; without them there is no safe first screen.
      AppLogger.error(LogFlow.startup, 'boot/preferences', 'could not load saved settings', error, stackTrace);
      rethrow;
    }
    // Crash reports go through Firebase, so it starts as soon as the user's choice about them can be read.
    final bool cloudReady = await FirebaseBoot.start(crashReports: preferences.getBool(PreferenceKeys.crashReports) ?? CrashlyticsReporter.onByDefault);

    // Re-applied each launch: the folder flag can be lost when iOS restores or moves the container.
    if (Platform.isIOS) await _guardAsync('osBackup', () => OsBackup.setIncluded(preferences.getBool(PreferenceKeys.osBackup) ?? false));

    AppLogger.info(LogFlow.startup, 'app/ready', 'app is ready', <String, Object?>{'cloudReady': cloudReady});
    runApp(
      ProviderScope(
        overrides: <Override>[preferencesProvider.overrideWithValue(preferences), cloudReadyProvider.overrideWithValue(cloudReady)],
        child: const PennyApp(),
      ),
    );
  }

  static void _registerLicences() {
    LicenseRegistry.addLicense(() async* {
      for (final MapEntry<String, String> licence in licenceAssets.entries) {
        yield LicenseEntryWithLineBreaks(<String>[licence.key], await rootBundle.loadString(licence.value));
      }
    });
  }

  static void _hookErrors() {
    FlutterError.onError = (FlutterErrorDetails details) {
      AppLogger.fatal(LogFlow.startup, 'app/flutterError', 'Flutter reported an error', details.exception, details.stack ?? StackTrace.current, <String, Object?>{
        'library': details.library,
      });
    };
    PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
      AppLogger.fatal(LogFlow.startup, 'app/uncaughtError', 'error nobody caught', error, stackTrace);

      return true;
    };
  }

  static void _guard(String step, VoidCallback body) {
    try {
      body();
      AppLogger.info(LogFlow.startup, 'boot/$step', 'startup step is ready');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, 'boot/$step', 'startup step did not run, the app goes on without it', error, stackTrace);
    }
  }

  static Future<void> _guardAsync(String step, Future<void> Function() body) async {
    try {
      await body();
      AppLogger.info(LogFlow.startup, 'boot/$step', 'startup step is ready');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, 'boot/$step', 'startup step did not run, the app goes on without it', error, stackTrace);
    }
  }
}
