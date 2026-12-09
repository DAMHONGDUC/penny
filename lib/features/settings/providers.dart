import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';

final NotifierProvider<ThemeModeController, ThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

/// Tự động / Sáng / Tối, stored per device and read before the first frame.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final String? stored = ref.read(preferencesProvider).getString(PreferenceKeys.themeMode);

    return ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system;
  }

  Future<void> select(ThemeMode mode) async {
    state = mode;
    try {
      await ref.read(preferencesProvider).setString(PreferenceKeys.themeMode, mode.name);
      AppLogger.info(LogFlow.settings, 'theme mode', <String, Object?>{'mode': mode.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'theme mode not saved', error, stackTrace, <String, Object?>{'mode': mode.name});
    }
  }
}
