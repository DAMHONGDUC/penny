import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/utils/id_utils.dart';
import '../domain/inbox_entry.dart';
import '../domain/inbox_repository.dart';

/// Wraps the OS gateway: whatever it shows or schedules is also kept for the Notifications screen, a daily nudge aside.
/// The repository is read per call, so a switch of database (sample data) never leaves it pointing at a closed one.
final class InboxNotificationGateway implements NotificationGateway {
  InboxNotificationGateway(this._inner, this._inbox, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final NotificationGateway _inner;
  final InboxRepository Function() _inbox;
  final DateTime Function() _now;

  @override
  Future<void> start({BillActionLabels? labels, void Function(String payload)? onBillPaid}) => _inner.start(labels: labels, onBillPaid: onBillPaid);

  @override
  Future<bool> requestPermission() => _inner.requestPermission();

  @override
  Future<void> show(Notice notice) async {
    await _inner.show(notice);
    await _keep(notice, _now());
  }

  @override
  Future<void> schedule(Notice notice) async {
    final DateTime? at = notice.at;

    if (at == null) return show(notice);
    await _inner.schedule(notice);
    if (notice.daily) return;
    await _drop(notice.id);
    await _keep(notice, at);
  }

  @override
  Future<void> cancel(int id) async {
    await _inner.cancel(id);
    await _drop(id);
  }

  Future<void> _drop(int id) async {
    try {
      await _inbox().dropUpcoming(id, _now());
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'inbox/dropUpcoming', 'could not take the upcoming notification out of the inbox', error, stackTrace, <String, Object?>{'id': id});
    }
  }

  Future<void> _keep(Notice notice, DateTime at) async {
    try {
      await _inbox().add(
        InboxEntry(
          id: IdUtils.newId(),
          noticeId: notice.id,
          title: notice.title,
          body: notice.inboxBody ?? notice.body,
          payload: notice.payload,
          amount: notice.amount,
          flow: notice.flow,
          fireAt: at,
        ),
      );
    } catch (error, stackTrace) {
      // The OS notice is out already; a missed line in the list must not undo that.
      AppLogger.error(LogFlow.notifications, 'inbox/keep', 'could not keep the notification in the inbox', error, stackTrace, <String, Object?>{'id': notice.id});
    }
  }
}
