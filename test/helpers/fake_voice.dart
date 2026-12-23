import 'dart:async';

import 'package:flutter/services.dart';
import 'package:penny/core/platform/voice_input.dart';

/// Hears what the test says: [say] on the way, [end] or [fail] to finish.
final class FakeVoice implements VoiceInput {
  Completer<String> _done = Completer<String>();
  ValueChanged<String>? _onPartial;
  int stops = 0;
  int cancels = 0;

  @override
  Future<String> listen({required String locale, required ValueChanged<String> onPartial}) {
    _done = Completer<String>();
    _onPartial = onPartial;

    return _done.future;
  }

  void say(String text) => _onPartial!(text);

  void end(String text) => _done.complete(text);

  void fail() => _done.completeError(PlatformException(code: 'voice'));

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> cancel() async {
    cancels++;
    if (!_done.isCompleted) _done.complete('');
  }
}
