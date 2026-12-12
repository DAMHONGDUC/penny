import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/app_logger.dart';

/// True once Firebase started; set by `AppBootstrap`. False in a build without the Firebase config files.
final Provider<bool> cloudReadyProvider = Provider<bool>((Ref ref) => false);

/// Starts Firebase from the bundled config. A build without it keeps working in phone-only mode.
final class FirebaseBoot {
  /// Where the Cloud Functions run (`firebase/functions/src/index.ts`).
  static const String functionsRegion = 'asia-southeast1';

  static Future<bool> start() async {
    try {
      await Firebase.initializeApp();
      // The unlock functions enforce App Check; a debug build prints a token to add in the console.
      await FirebaseAppCheck.instance.activate(
        providerApple: kDebugMode ? const AppleDebugProvider() : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      );
      AppLogger.info(LogFlow.startup, 'firebase', <String, Object?>{'apps': Firebase.apps.length, 'appCheckDebug': kDebugMode});

      return true;
    } catch (error, stackTrace) {
      // Expected until GoogleService-Info.plist is added; cloud mode stays unavailable.
      AppLogger.warning(LogFlow.startup, 'firebase skipped', <String, Object?>{'error': error.toString(), 'stack': stackTrace.toString().split('\n').first});

      return false;
    }
  }
}
