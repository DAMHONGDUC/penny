/// A notification to show now or at [at].
final class Notice {
  const Notice({required this.id, required this.title, required this.body, required this.payload, this.at});

  final int id;
  final String title;
  final String body;

  /// Read back when the user taps it: `bill:<id>:<period>` or `budget`.
  final String payload;
  final DateTime? at;
}

/// The OS notification centre, behind a contract so logic and widget tests run without it.
abstract interface class NotificationGateway {
  /// Early setup, so a notice that launched the app is routed.
  Future<void> start();

  /// Asked when the user first turns on the budget or a deadline, never at launch.
  Future<bool> requestPermission();

  Future<void> show(Notice notice);

  Future<void> schedule(Notice notice);

  Future<void> cancel(int id);
}

/// Id ranges, so one feature never cancels another's notices.
final class NoticeIds {
  static const int budgetWarn = 1;
  static const int budgetOver = 2;

  /// Bill reminders take [billFirst] up to [billFirst] + 63.
  static const int billFirst = 1000;
  static const int billSlots = 64;
}

/// Payload prefixes.
final class NoticePayload {
  static const String bill = 'bill';
  static const String budget = 'budget';
  static const String separator = ':';
}
