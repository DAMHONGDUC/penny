import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import '../../core/notifications/providers.dart';
import 'data/log_reminder_service.dart';
import 'domain/log_reminder.dart';

final NotifierProvider<LogReminderController, LogReminder> logReminderProvider = NotifierProvider<LogReminderController, LogReminder>(LogReminderController.new);

final Provider<LogReminderService> logReminderServiceProvider = Provider<LogReminderService>((Ref ref) => LogReminderService(ref.watch(notificationGatewayProvider)));

/// The nudges live in preferences, like the other per-device reminders; on until the user turns them off.
class LogReminderController extends Notifier<LogReminder> {
  @override
  LogReminder build() {
    final SharedPreferences prefs = ref.read(preferencesProvider);

    return LogReminder(
      on: prefs.getBool(PreferenceKeys.logRemindOn) ?? true,
      nudges: <LogSlot, LogNudge>{
        for (final LogSlot slot in LogSlot.values)
          slot: (
            on: prefs.getBool(PreferenceKeys.logSlotOn(slot.name)) ?? true,
            minutes: prefs.getInt(PreferenceKeys.logSlotMinutes(slot.name)) ?? slot.defaultMinutes,
          ),
      },
    );
  }

  Future<void> save(LogReminder reminder) async {
    final SharedPreferences prefs = ref.read(preferencesProvider);
    final Map<String, Object?> logData = <String, Object?>{'on': reminder.on, for (final LogSlot slot in LogSlot.values) slot.name: reminder.of(slot).toString()};

    state = reminder;
    try {
      await prefs.setBool(PreferenceKeys.logRemindOn, reminder.on);
      for (final LogSlot slot in LogSlot.values) {
        await prefs.setBool(PreferenceKeys.logSlotOn(slot.name), reminder.of(slot).on);
        await prefs.setInt(PreferenceKeys.logSlotMinutes(slot.name), reminder.of(slot).minutes);
      }
      AppLogger.info(LogFlow.settings, 'logReminder/save', 'daily logging reminder saved', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'logReminder/save', 'could not save the daily logging reminder', error, stackTrace, logData);
    }
  }
}
