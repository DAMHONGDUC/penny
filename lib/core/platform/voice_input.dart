import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/app_logger.dart';

/// Speech to text, behind a contract so widget tests run without a microphone.
abstract interface class VoiceInput {
  /// Listens until the user stops or falls silent, and answers with the whole text: empty when nothing was said.
  /// [onPartial] gets the text so far. Throws when the phone cannot listen.
  Future<String> listen({required String locale, required ValueChanged<String> onPartial});

  /// No more sound; [listen] then answers with the last words in it.
  Future<void> stop();

  /// Ends at once.
  Future<void> cancel();
}

/// Null where there is nothing to listen with, so no button is shown.
final Provider<VoiceInput?> voiceInputProvider = Provider<VoiceInput?>((Ref ref) => Platform.isIOS || Platform.isAndroid ? ChannelVoiceInput() : null);

/// The phone's own recogniser through `penny/voice`: Apple's Speech, or Android's voice dialog. What was said is never logged.
final class ChannelVoiceInput implements VoiceInput {
  static const MethodChannel _channel = MethodChannel('penny/voice');

  @override
  Future<String> listen({required String locale, required ValueChanged<String> onPartial}) async {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'partial') onPartial(call.arguments as String);
    });
    try {
      final String text = await _channel.invokeMethod<String>('listen', locale) ?? '';

      AppLogger.info(LogFlow.quickNote, 'voice/listen', 'speech read', <String, Object?>{'locale': locale, 'length': text.length});

      return text;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.quickNote, 'voice/listen', 'could not listen', error, stackTrace, <String, Object?>{'locale': locale});
      rethrow;
    }
  }

  @override
  Future<void> stop() => _end('stop');

  @override
  Future<void> cancel() => _end('cancel');

  Future<void> _end(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.quickNote, 'voice/end', 'could not stop listening', error, stackTrace, <String, Object?>{'method': method});
    }
  }
}
