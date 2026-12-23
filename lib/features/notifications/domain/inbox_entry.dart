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

  /// About one transaction, whose [body] is written as "what happened: its name".
  bool get _namesTransaction => kind == NoticePayload.transaction || kind == NoticePayload.pending;

  int get _nameAt => _namesTransaction ? body.indexOf(_nameMark) : -1;

  static const String _nameMark = ': ';

  /// The line to read first: the transaction's name, or the whole [body].
  String get headline => _nameAt < 0 ? body : body.substring(_nameAt + _nameMark.length);

  /// What happened to that transaction; null when [headline] already says everything.
  String? get event => _nameAt < 0 ? null : body.substring(0, _nameAt);
}
