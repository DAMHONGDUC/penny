import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_env.dart';
import '../logging/app_logger.dart';

/// The second Firebase app: a project with no billing, for Gemini alone, so nothing it does can cost money or touch the
/// user's cloud data. Started on the first question, never at launch.
final class AiFirebase {
  static const String appName = 'penny-ai';

  Future<FirebaseAI>? _started;

  /// A failed start is tried again next time.
  Future<FirebaseAI> start() => _started ??= _start().onError((Object error, StackTrace stackTrace) {
    _started = null;
    Error.throwWithStackTrace(error, stackTrace);
  });

  Future<FirebaseAI> _start() async {
    try {
      final FirebaseApp app = await Firebase.initializeApp(
        name: appName,
        options: const FirebaseOptions(apiKey: AiEnv.apiKey, appId: AiEnv.appId, messagingSenderId: AiEnv.senderId, projectId: AiEnv.projectId),
      );

      // Google refuses a call with no App Check token; a debug build prints one to add in the console.
      await FirebaseAppCheck.instanceFor(app: app).activate(
        providerApple: kDebugMode ? const AppleDebugProvider() : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      );
      AppLogger.info(LogFlow.ai, 'firebase/start', 'the Gemini project started', <String, Object?>{'appCheckDebug': kDebugMode});

      return FirebaseAI.googleAI(app: app);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.ai, 'firebase/start', 'could not start the Gemini project', error, stackTrace);
      rethrow;
    }
  }
}
