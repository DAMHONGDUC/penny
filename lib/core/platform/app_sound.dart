import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../logging/app_logger.dart';

/// Short sounds of the app's own; the phone's silent switch keeps them quiet.
enum AppSound {
  success('assets/sounds/notice_success.wav'),
  error('assets/sounds/notice_error.wav'),
  info('assets/sounds/notice_info.wav');

  const AppSound(this.asset);

  static const MethodChannel _channel = MethodChannel('penny/sound');

  final String asset;

  /// Never waited for and never fails: a sound only goes along with what is on screen.
  void play() {
    if (Platform.isIOS || Platform.isAndroid) unawaited(send());
  }

  Future<void> send() async {
    try {
      await _channel.invokeMethod<void>('play', asset);
    } catch (error) {
      // Not an error report: the next error notice would be taken to be about it.
      AppLogger.warning(LogFlow.notifications, 'sound/play', 'could not play a sound', <String, Object?>{'sound': name, 'error': error});
    }
  }
}
