import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/savings_goal.dart';

/// Replaces every scheduled savings reminder with the goal's current answer.
final class SavingsReminderService {
  const SavingsReminderService(this._gateway);

  final NotificationGateway _gateway;

  Future<int> reschedule(AppLocalizations l10n, SavingsGoal goal, {required bool met, DateTime? now}) async {
    try {
      final List<DateTime> times = goal.remindTimes(now ?? DateTime.now(), met: met);

      for (int slot = 0; slot < NoticeIds.savingsSlots; slot++) {
        await _gateway.cancel(NoticeIds.savingsFirst + slot);
      }
      for (final (int slot, DateTime at) in times.take(NoticeIds.savingsSlots).indexed) {
        // The OS text never carries the amount, it shows on a locked screen; the Notifications screen names the target.
        await _gateway.schedule(
          Notice(
            id: NoticeIds.savingsFirst + slot,
            title: l10n.appName,
            body: l10n.savingsNotice,
            payload: NoticePayload.savings,
            at: at,
            amount: goal.target > 0 ? goal.target : goal.investTarget,
            flow: NoticeFlow.out,
          ),
        );
      }
      AppLogger.info(LogFlow.notifications, 'savingsReminder/reschedule', 'savings reminders rescheduled', <String, Object?>{'target': goal.isSet, 'on': goal.remindOn, 'alerts': times.length});

      return times.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'savingsReminder/reschedule', 'could not reschedule savings reminders', error, stackTrace);

      return 0;
    }
  }
}
