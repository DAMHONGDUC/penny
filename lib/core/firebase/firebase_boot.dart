import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_design_core/common.dart';

import '../logging/app_logger.dart';
import 'crashlytics_reporter.dart';

/// True once Firebase started; set by `AppBootstrap`. False in a build without the Firebase config files.
final Provider<bool> cloudReadyProvider = Provider<bool>((Ref ref) => false);

/// Starts Firebase from the bundled config. A build without it keeps working in phone-only mode.
final class FirebaseBoot {
  /// Where the Cloud Functions run (`firebase/functions/src/index.ts`).
  static const String functionsRegion = 'asia-southeast1';

  /// [crashReports] is the user's choice in Settings; while it is off, nothing is sent.
  static Future<bool> start({required bool crashReports}) async {
    try {
      await Firebase.initializeApp();
      await _startCrashReports(crashReports);
      // The unlock functions enforce App Check; a debug build prints a token to add in the console.
      await FirebaseAppCheck.instance.activate(
        providerApple: kDebugMode ? const AppleDebugProvider() : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      );
      AppLogger.info(LogFlow.startup, 'firebase/start', 'Firebase started', <String, Object?>{'apps': Firebase.apps.length, 'appCheckDebug': kDebugMode});

      return true;
    } catch (error, stackTrace) {
      if (_isMissingConfig(error)) {
        AppLogger.special(LogFlow.startup, 'firebase/skip', 'this build has no Firebase config file, cloud features stay off');
      } else {
        AppLogger.error(LogFlow.startup, 'firebase/start', 'could not start Firebase', error, stackTrace);
      }

      return false;
    }
  }

  /// Guarded apart: without crash reports the sync still works.
  static Future<void> _startCrashReports(bool enabled) async {
    try {
      final CrashlyticsReporter reporter = CrashlyticsReporter(FirebaseCrashlytics.instance);

      await reporter.setEnabled(enabled);
      SDCrashReporter.attach(reporter);
      AppLogger.info(LogFlow.startup, 'crashReports/start', 'crash reports are ready', <String, Object?>{'enabled': enabled});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, 'crashReports/start', 'could not start crash reports', error, stackTrace, <String, Object?>{'enabled': enabled});
    }
  }

  /// Expected until the Firebase config files are added: iOS says "not-initialized", Android finds no resource.
  static bool _isMissingConfig(Object error) =>
      (error is FirebaseException && error.code == 'not-initialized') ||
      (error is PlatformException && (error.message ?? '').contains('FirebaseOptions from resource'));
}
