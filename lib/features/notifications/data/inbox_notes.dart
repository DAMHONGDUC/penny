import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/utils/id_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../domain/inbox_entry.dart';
import '../domain/inbox_repository.dart';

/// Events the user did not get an OS notice for but still wants listed: a transaction recorded, a payment waiting.
/// Each one names its amount.
final class InboxNotes {
  const InboxNotes(this._inbox, {this.clock});

  final InboxRepository Function() _inbox;
  /// Replaced in tests.
  final DateTime Function()? clock;

  /// A transaction was saved: "Spent", "Received", or "Waiting for you" for a QR payment not paid yet.
  Future<void> saved(TransactionRecord record, AppLocalizations l10n) {
    final String name = record.displayTitle;
    final String body = record.isPending ? l10n.notifPendingNew(name) : (record.isIncome ? l10n.notifReceived(name) : l10n.notifSpent(name));

    return _keep(record, body, l10n);
  }

  /// A pending payment was confirmed as paid.
  Future<void> confirmed(TransactionRecord record, AppLocalizations l10n) => _keep(record, l10n.notifPendingDone(record.displayTitle), l10n);

  Future<void> _keep(TransactionRecord record, String body, AppLocalizations l10n) async {
    final DateTime now = (clock ?? DateTime.now)();

    try {
      await _inbox().add(
        InboxEntry(
          id: IdUtils.newId(),
          title: l10n.appName,
          body: body,
          payload: <String>[record.isPending ? NoticePayload.pending : NoticePayload.transaction, record.id].join(NoticePayload.separator),
          amount: record.amount,
          flow: record.isIncome ? NoticeFlow.income : NoticeFlow.out,
          fireAt: now,
        ),
      );
    } catch (error, stackTrace) {
      // The transaction is saved already; a missed line in the list must not undo that.
      AppLogger.error(LogFlow.notifications, 'inbox/note', 'could not note the transaction in the inbox', error, stackTrace, <String, Object?>{'transaction': record.id});
    }
  }
}
