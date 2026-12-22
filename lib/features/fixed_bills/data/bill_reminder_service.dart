import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder_planner.dart';
import '../domain/saved_qr.dart';
import '../domain/saved_qr_repository.dart';

/// Replaces every scheduled bill reminder with the planner's current answer (PLAN.md §2.8 step 1).
final class BillReminderService {
  const BillReminderService(this._repository, this._gateway);

  final SavedQrRepository _repository;
  final NotificationGateway _gateway;

  Future<int> reschedule(AppLocalizations l10n, {DateTime? now}) async {
    try {
      final List<SavedQr> bills = await _repository.all();
      final Map<String, SavedQr> byId = <String, SavedQr>{for (final SavedQr bill in bills) bill.id: bill};
      final List<ReminderAlert> alerts = ReminderPlanner.planAll(bills, now ?? DateTime.now());

      for (int slot = 0; slot < NoticeIds.billSlots; slot++) {
        await _gateway.cancel(NoticeIds.billFirst + slot);
      }
      for (final (int slot, ReminderAlert alert) in alerts.indexed) {
        await _gateway.schedule(
          Notice(
            id: NoticeIds.billFirst + slot,
            title: l10n.appName,
            body: text(l10n, byId[alert.savedQrId]!.name, alert),
            payload: <String>[NoticePayload.bill, alert.savedQrId, alert.period].join(NoticePayload.separator),
            at: alert.at,
            income: byId[alert.savedQrId]!.isIncome,
            // For the Notifications screen only: the OS text never carries it.
            amount: byId[alert.savedQrId]!.amountMode == AmountMode.ask ? null : byId[alert.savedQrId]!.amount,
            flow: byId[alert.savedQrId]!.isIncome ? NoticeFlow.income : NoticeFlow.fixedBill,
          ),
        );
      }
      AppLogger.info(LogFlow.fixedBills, 'reminder/reschedule', 'fixed item reminders rescheduled', <String, Object?>{'bills': bills.length, 'alerts': alerts.length});

      return alerts.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'reminder/reschedule', 'could not reschedule fixed item reminders', error, stackTrace);

      return 0;
    }
  }

  /// Never the amount: the text shows on a locked screen (PLAN.md §2.8 point 5).
  static String text(AppLocalizations l10n, String name, ReminderAlert alert) {
    final int days = alert.dueDate.difference(DateTime(alert.at.year, alert.at.month, alert.at.day)).inDays;

    return switch (alert.kind) {
      ReminderKind.overdue => l10n.billNoticeOverdue(name),
      ReminderKind.due => l10n.billNoticeDue(name),
      ReminderKind.before => days == 1 ? l10n.billNoticeTomorrow(name) : l10n.billNoticeBefore(name, days),
    };
  }
}
