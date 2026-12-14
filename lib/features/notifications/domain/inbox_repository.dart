import 'inbox_entry.dart';

/// The notices kept for the Notifications screen.
abstract interface class InboxRepository {
  Future<void> add(InboxEntry entry);

  /// Drops what [noticeId] planned that is not due yet at [now]; what already fired stays.
  Future<void> dropUpcoming(int noticeId, DateTime now);

  /// Newest first; only what is due at [now].
  Stream<List<InboxEntry>> watchDue(DateTime now);

  Stream<int> watchUnread(DateTime now);

  Future<void> markRead(String id, DateTime now);

  Future<void> markAllRead(DateTime now);
}
