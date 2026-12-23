import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/app_env.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import 'data/gemini_gateway.dart';
import 'domain/ai_gateway.dart';

/// Gemini as this build could use it, whatever Settings says; null keeps everything on the phone.
/// iOS only: App Check on a directly installed APK is not proven yet.
final Provider<AiGateway?> aiBackendProvider = Provider<AiGateway?>((Ref ref) {
  final bool usable = Platform.isIOS && AiEnv.isSet;

  AppLogger.info(LogFlow.ai, 'backend/choose', usable ? 'Gemini can help read' : 'reading stays on the phone', <String, Object?>{'ios': Platform.isIOS, 'keys': AiEnv.isSet});

  return usable ? GeminiGateway() : null;
});

/// The only gateway features ask: null when the build has none or the user switched it off in Settings.
final Provider<AiGateway?> aiGatewayProvider = Provider<AiGateway?>((Ref ref) => ref.watch(aiEnabledProvider) ? ref.watch(aiBackendProvider) : null);

/// Whether Gemini may help read: on until the user switches it off in Settings, with no question asked on the way.
final NotifierProvider<AiEnabledController, bool> aiEnabledProvider = NotifierProvider<AiEnabledController, bool>(AiEnabledController.new);

final class AiEnabledController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.aiEnabled) ?? true;

  Future<void> set(bool on) async {
    state = on;
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.aiEnabled, on);
      AppLogger.special(LogFlow.ai, 'switch/change', 'use of Gemini switched', <String, Object?>{'on': on});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.ai, 'switch/change', 'could not save the Gemini choice', error, stackTrace, <String, Object?>{'on': on});
    }
  }
}
