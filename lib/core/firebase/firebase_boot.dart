import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/app_logger.dart';

/// True once Firebase started; set by `AppBootstrap`. False in a build without the Firebase config files.
final Provider<bool> cloudReadyProvider = Provider<bool>((Ref ref) => false);

/// Starts Firebase from the bundled config. A build without it keeps working in phone-only mode.
final class FirebaseBoot {
  static Future<bool> start() async {
    try {
      await Firebase.initializeApp();
      AppLogger.info(LogFlow.startup, 'firebase', <String, Object?>{'apps': Firebase.apps.length});

      return true;
    } catch (error, stackTrace) {
      // Expected until GoogleService-Info.plist is added; cloud mode stays unavailable.
      AppLogger.warning(LogFlow.startup, 'firebase skipped', <String, Object?>{'error': error.toString(), 'stack': stackTrace.toString().split('\n').first});

      return false;
    }
  }
}
