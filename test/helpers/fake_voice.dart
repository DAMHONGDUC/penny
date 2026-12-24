import 'dart:async';

import 'package:flutter/services.dart';
import 'package:penny/core/platform/voice_input.dart';

/// Hears what the test says: [say] and [sound] on the way, [end] or [fail] to finish.
final class FakeVoice implements VoiceInput {
  Completer<String> _done = Completer<String>();
  ValueChanged<String>? _onPartial;
  ValueChanged<double>? _onLevel;
  int stops = 0;
  int cancels = 0;

  @override
  Future<String> listen({required String locale, required ValueChanged<String> onPartial, required ValueChanged<double> onLevel}) {
    _done = Completer<String>();
    _onPartial = onPartial;
    _onLevel = onLevel;

    return _done.future;
  }

  void say(String text) => _onPartial!(text);

  void sound(double level) => _onLevel!(level);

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
