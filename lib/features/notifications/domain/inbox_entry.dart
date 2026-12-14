import '../../../core/notifications/notification_gateway.dart';

/// One line of the Notifications screen.
final class InboxEntry {
  const InboxEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
    required this.fireAt,
    this.noticeId,
    this.amount,
    this.flow = NoticeFlow.none,
    this.readAt,
  });

  final String id;
  final int? noticeId;
  final String title;
  final String body;
  final String payload;
  final int? amount;
  final NoticeFlow flow;
  final DateTime fireAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  /// The payload's first part, which picks the icon: `bill`, `budget`, `savings`, `tx` or `pending`.
  String get kind => payload.split(NoticePayload.separator).first;
}
