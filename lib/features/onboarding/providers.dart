import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';

final NotifierProvider<OnboardingController, bool> onboardedProvider = NotifierProvider<OnboardingController, bool>(OnboardingController.new);

/// Whether the welcome pages were seen; a device choice kept in preferences, shown once before the storage choice.
class OnboardingController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.onboarded) ?? false;

  Future<void> finish({required int atPage}) async {
    // Moves on even if the flag cannot be saved: the pages showing once more is harmless.
    state = true;
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.onboarded, true);
      AppLogger.special(LogFlow.startup, 'onboarding/finish', 'welcome pages finished', <String, Object?>{'page': atPage});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.startup, 'onboarding/finish', 'could not save that the welcome pages are finished', error, stackTrace, <String, Object?>{'page': atPage});
    }
  }
}
