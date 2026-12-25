import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bootstrap/core_providers.dart';
import '../constants/preference_keys.dart';
import '../logging/app_logger.dart';

/// The notice sounds a user can pick, lightest first; all made for Penny.
enum NoticeSoundSet { air, drop, chime, off }

/// Short sounds of the app's own; the phone's silent switch keeps them quiet.
enum AppSound {
  success,
  error,
  info;

  static const MethodChannel _channel = MethodChannel('penny/sound');

  /// Null when [set] is off.
  String? assetIn(NoticeSoundSet set) => set == NoticeSoundSet.off ? null : 'assets/sounds/${set.name}_$name.wav';

  /// Never waited for and never fails: a sound only goes along with what is on screen.
  void play(NoticeSoundSet set) {
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android)) unawaited(send(set));
  }

  Future<void> send(NoticeSoundSet set) async {
    final String? asset = assetIn(set);

    if (asset == null) return;
    try {
      await _channel.invokeMethod<void>('play', asset);
    } catch (error) {
      // Not an error report: the next error notice would be taken to be about it.
      AppLogger.warning(LogFlow.notifications, 'sound/play', 'could not play a sound', <String, Object?>{'sound': name, 'set': set.name, 'error': error});
    }
  }
}

final NotifierProvider<NoticeSoundController, NoticeSoundSet> noticeSoundProvider = NotifierProvider<NoticeSoundController, NoticeSoundSet>(NoticeSoundController.new);

/// The set picked in Settings, saved on this phone; the lightest one until then.
final class NoticeSoundController extends Notifier<NoticeSoundSet> {
  @override
  NoticeSoundSet build() => NoticeSoundSet.values.asNameMap()[ref.read(preferencesProvider).getString(PreferenceKeys.noticeSound)] ?? NoticeSoundSet.air;

  /// Plays the picked set, so the choice is heard at once.
  Future<void> select(NoticeSoundSet set) async {
    state = set;
    AppSound.success.play(set);
    try {
      await ref.read(preferencesProvider).setString(PreferenceKeys.noticeSound, set.name);
      AppLogger.info(LogFlow.settings, 'noticeSound/change', 'notice sound changed', <String, Object?>{'set': set.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'noticeSound/change', 'could not save the notice sound', error, stackTrace, <String, Object?>{'set': set.name});
    }
  }
}
