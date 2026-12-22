import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../domain/inbox_entry.dart';
import '../domain/inbox_repository.dart';

/// The inbox in the on-device database.
final class LocalInboxRepository implements InboxRepository {
  const LocalInboxRepository(this._db);

  /// The screen shows the latest this many.
  static const int listLimit = 200;

  final AppDatabase _db;

  @override
  Future<void> add(InboxEntry entry) async {
    await _db.into(_db.inboxEntries).insertOnConflictUpdate(
          InboxEntriesCompanion.insert(
            id: entry.id,
            noticeId: Value<int?>(entry.noticeId),
            title: entry.title,
            body: entry.body,
            payload: entry.payload,
            amount: Value<int?>(entry.amount),
            flow: Value<String>(entry.flow.name),
            fireAt: entry.fireAt,
            readAt: Value<DateTime?>(entry.readAt),
          ),
        );
    AppLogger.info(LogFlow.notifications, 'inbox/add', 'notification added to the inbox', <String, Object?>{'id': entry.id, 'payload': entry.payload, 'amount': entry.amount, 'at': entry.fireAt.toIso8601String()});
  }

  @override
  Future<void> dropUpcoming(int noticeId, DateTime now) async {
    final int dropped = await (_db.delete(_db.inboxEntries)..where(($InboxEntriesTable e) => e.noticeId.equals(noticeId) & e.fireAt.isBiggerThanValue(now))).go();

    if (dropped > 0) AppLogger.info(LogFlow.notifications, 'inbox/dropUpcoming', 'upcoming notification taken out of the inbox', <String, Object?>{'noticeId': noticeId, 'dropped': dropped});
  }

  @override
  Stream<List<InboxEntry>> watchDue(DateTime now) {
    final SimpleSelectStatement<$InboxEntriesTable, InboxRow> query = _db.select(_db.inboxEntries)
      ..where(($InboxEntriesTable e) => e.fireAt.isSmallerOrEqualValue(now))
      ..orderBy(<OrderClauseGenerator<$InboxEntriesTable>>[($InboxEntriesTable e) => OrderingTerm.desc(e.fireAt)])
      ..limit(listLimit);

    return query.watch().map((List<InboxRow> rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<int> watchUnread(DateTime now) {
    final SimpleSelectStatement<$InboxEntriesTable, InboxRow> query = _db.select(_db.inboxEntries)
      ..where(($InboxEntriesTable e) => e.readAt.isNull() & e.fireAt.isSmallerOrEqualValue(now));

    return query.watch().map((List<InboxRow> rows) => rows.length);
  }

  @override
  Future<void> markRead(String id, DateTime now) async {
    await (_db.update(_db.inboxEntries)..where(($InboxEntriesTable e) => e.id.equals(id) & e.readAt.isNull())).write(InboxEntriesCompanion(readAt: Value<DateTime?>(now)));
    AppLogger.info(LogFlow.notifications, 'inbox/read', 'inbox notification marked read', <String, Object?>{'id': id});
  }

  @override
  Future<void> markAllRead(DateTime now) async {
    final int changed = await (_db.update(_db.inboxEntries)..where(($InboxEntriesTable e) => e.readAt.isNull() & e.fireAt.isSmallerOrEqualValue(now)))
        .write(InboxEntriesCompanion(readAt: Value<DateTime?>(now)));

    AppLogger.info(LogFlow.notifications, 'inbox/readAll', 'all inbox notifications marked read', <String, Object?>{'changed': changed});
  }

  InboxEntry _toDomain(InboxRow row) => InboxEntry(
        id: row.id,
        noticeId: row.noticeId,
        title: row.title,
        body: row.body,
        payload: row.payload,
        amount: row.amount,
        flow: NoticeFlow.values.asNameMap()[row.flow] ?? NoticeFlow.none,
        fireAt: row.fireAt,
        readAt: row.readAt,
      );
}
