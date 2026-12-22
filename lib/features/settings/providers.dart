import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import '../../core/platform/os_backup.dart';
import '../categories/providers.dart';

/// Languages the app ships; the code is the ARB locale.
enum AppLanguage {
  vi,
  en;

  Locale get locale => Locale(name);
}

final NotifierProvider<LanguageController, AppLanguage?> languageProvider = NotifierProvider<LanguageController, AppLanguage?>(LanguageController.new);

/// The language picked in Settings; null follows the phone (Vietnamese when the phone's is not shipped).
class LanguageController extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() => AppLanguage.values.asNameMap()[ref.read(preferencesProvider).getString(PreferenceKeys.language)];

  Future<void> select(AppLanguage language) async {
    state = language;
    try {
      await ref.read(preferencesProvider).setString(PreferenceKeys.language, language.name);
      AppLogger.info(LogFlow.settings, 'language', <String, Object?>{'language': language.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'language not saved', error, stackTrace, <String, Object?>{'language': language.name});
    }
  }
}

final NotifierProvider<ThemeModeController, ThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

/// Auto / Light / Dark, stored per device and read before the first frame.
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

/// Whether iPhone backups carry Penny's data; off unless the user turns it on.
final NotifierProvider<OsBackupController, bool> osBackupProvider = NotifierProvider<OsBackupController, bool>(OsBackupController.new);

final class OsBackupController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.osBackup) ?? false;

  /// Flags the folder first, so the switch never shows a state the files are not in.
  Future<void> set(bool included) async {
    await OsBackup.setIncluded(included);
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.osBackup, included);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'os backup choice not saved', error, stackTrace, <String, Object?>{'included': included});
    }
    state = included;
  }
}

final Provider<DataActions> dataActionsProvider = Provider<DataActions>(DataActions.new);

/// Delete-all: it ends by forgetting which months were prepared.
final class DataActions {
  const DataActions(this._ref);

  final Ref _ref;

  Future<void> deleteAll() async {
    try {
      await _ref.read(databaseProvider).wipe(fixedBills: true);
      _ref.invalidate(monthReadyProvider);
      AppLogger.info(LogFlow.settings, 'delete all');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'delete all failed', error, stackTrace);
      rethrow;
    }
  }
}
