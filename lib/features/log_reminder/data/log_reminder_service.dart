import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/log_reminder.dart';

/// Replaces the scheduled nudges with the user's current choice. Each repeats daily by itself, so it takes one of the
/// OS's pending slots and keeps firing while the app stays closed.
final class LogReminderService {
  const LogReminderService(this._gateway);

  final NotificationGateway _gateway;

  Future<int> reschedule(AppLocalizations l10n, LogReminder reminder, {DateTime? now}) async {
    int scheduled = 0;

    try {
      for (final LogSlot slot in LogSlot.values) {
        final int id = NoticeIds.logFirst + slot.index;
        final DateTime? at = reminder.nextAt(slot, now ?? DateTime.now());

        await _gateway.cancel(id);
        if (at == null) continue;
        await _gateway.schedule(Notice(id: id, title: l10n.appName, body: text(l10n, slot), payload: NoticePayload.log, at: at, daily: true));
        scheduled++;
      }
      AppLogger.info(LogFlow.notifications, 'logReminder/reschedule', 'daily logging reminders rescheduled', <String, Object?>{'on': reminder.on, 'scheduled': scheduled});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'logReminder/reschedule', 'could not reschedule the daily logging reminders', error, stackTrace, <String, Object?>{'scheduled': scheduled});
    }

    return scheduled;
  }

  static String text(AppLocalizations l10n, LogSlot slot) => switch (slot) {
    LogSlot.morning => l10n.logNoticeMorning,
    LogSlot.noon => l10n.logNoticeNoon,
    LogSlot.evening => l10n.logNoticeEvening,
  };
}
