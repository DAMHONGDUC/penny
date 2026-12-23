import 'dart:async';

import '../../../core/logging/app_logger.dart';

/// How long the user waits for Gemini before the phone's own reading is used.
abstract final class AiWait {
  static const Duration note = Duration(seconds: 8);

  /// A photo has to be sent first; the user watches a "reading" state.
  static const Duration bill = Duration(seconds: 20);
}

/// The one way a question is asked: a slow, refused (429, App Check) or offline Gemini gives null, never an error on screen.
abstract final class AiAsk {
  static Future<T?> orNull<T>(String action, Duration wait, Future<T> Function() ask) async {
    final Stopwatch watch = Stopwatch()..start();

    try {
      final T answer = await ask().timeout(wait);

      AppLogger.info(LogFlow.ai, 'ask/$action', 'Gemini answered', <String, Object?>{'ms': watch.elapsedMilliseconds});

      return answer;
    } catch (error, stackTrace) {
      // Expected on a free quota and a phone's network, so a warning: it would bury real errors in Crashlytics.
      AppLogger.warning(LogFlow.ai, 'ask/$action', 'no answer from Gemini, the phone reads it alone', <String, Object?>{
        'ms': watch.elapsedMilliseconds,
        'error': '$error',
        'stack': stackTrace.toString().split('\n').first,
      });

      return null;
    }
  }
}
