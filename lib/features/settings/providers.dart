import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/crashlytics_reporter.dart';
import '../../core/firebase/firebase_boot.dart';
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
      AppLogger.special(LogFlow.settings, 'language/change', 'app language changed', <String, Object?>{'language': language.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'language/change', 'could not save the language', error, stackTrace, <String, Object?>{'language': language.name});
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
      AppLogger.info(LogFlow.settings, 'theme/change', 'theme changed', <String, Object?>{'mode': mode.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'theme/change', 'could not save the theme', error, stackTrace, <String, Object?>{'mode': mode.name});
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
      AppLogger.error(LogFlow.settings, 'osBackup/save', 'could not save the phone backup choice', error, stackTrace, <String, Object?>{'included': included});
    }
    state = included;
  }
}

/// Switches the sending of error reports; null in a build without Firebase, where there is nothing to switch.
final Provider<Future<void> Function(bool enabled)?> crashReportSwitchProvider = Provider<Future<void> Function(bool enabled)?>(
  (Ref ref) => ref.watch(cloudReadyProvider) ? CrashlyticsReporter(FirebaseCrashlytics.instance).setEnabled : null,
);

/// Whether errors are sent to Crashlytics; on until the user turns it off.
final NotifierProvider<CrashReportsController, bool> crashReportsProvider = NotifierProvider<CrashReportsController, bool>(CrashReportsController.new);

final class CrashReportsController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.crashReports) ?? CrashlyticsReporter.onByDefault;

  /// Crashlytics first, so the switch never says off while reports still go out.
  Future<void> set(bool enabled) async {
    try {
      await ref.read(crashReportSwitchProvider)?.call(enabled);
      await ref.read(preferencesProvider).setBool(PreferenceKeys.crashReports, enabled);
      state = enabled;
      AppLogger.special(LogFlow.settings, 'crashReports/change', 'error reports switched', <String, Object?>{'enabled': enabled});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'crashReports/change', 'could not switch error reports', error, stackTrace, <String, Object?>{'enabled': enabled});
      rethrow;
    }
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
      AppLogger.special(LogFlow.settings, 'data/deleteAll', 'all data deleted');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'data/deleteAll', 'could not delete all data', error, stackTrace);
      rethrow;
    }
  }
}
