/// The colour a notice's amount is shown in on the Notifications screen: money out red, in green, a fixed bill's yellow.
enum NoticeFlow { none, out, income, fixedBill }

/// A notification to show now or at [at].
final class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
    this.at,
    this.daily = false,
    this.income = false,
    this.inboxBody,
    this.amount,
    this.flow = NoticeFlow.none,
  });

  final int id;
  final String title;
  final String body;

  /// A bill reminder carries the Pay now / Paid actions; a recurring income's reminder does not, they would not fit it.
  bool get isBill => !income && payload.startsWith('${NoticePayload.bill}${NoticePayload.separator}');

  /// A reminder for money coming in.
  final bool income;

  /// Read back when the user taps it: one of [NoticePayload].
  final String payload;
  final DateTime? at;

  /// Fires every day at [at]'s time, starting at [at]. A nudge, so the Notifications screen does not list it.
  final bool daily;

  /// What the Notifications screen shows when it must say more than the OS text does (the budget text hides its amounts there).
  final String? inboxBody;

  /// The money this notice is about, kept for the Notifications screen only: the OS text never carries it.
  final int? amount;
  final NoticeFlow flow;
}

/// The OS notification centre, behind a contract so logic and widget tests run without it.
abstract interface class NotificationGateway {
  /// Early setup, so a notice that launched the app is routed. [labels] name the bill actions;
  /// [onBillPaid] gets the payload when "Paid" is tapped (a plain tap or "Pay now" goes to the router).
  Future<void> start({BillActionLabels? labels, void Function(String payload)? onBillPaid});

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
  static const int budgetHalf = 3;

  /// Bill reminders take [billFirst] up to [billFirst] + 63.
  static const int billFirst = 1000;
  static const int billSlots = 64;

  /// Savings reminders: the first days of this month and of the next.
  static const int savingsFirst = 2000;
  static const int savingsSlots = 14;

  /// The spending log's daily nudges, one per part of the day.
  static const int logFirst = 3000;
}

/// The words on a bill reminder's two buttons, in the app's language.
final class BillActionLabels {
  const BillActionLabels({required this.payNow, required this.paid});

  final String payNow;
  final String paid;
}

/// Action ids on a bill reminder; iOS shows them on a long press.
final class NoticeActions {
  static const String billCategory = 'bill';
  static const String payNow = 'pay_now';
  static const String paid = 'paid';
}

/// Payload prefixes.
final class NoticePayload {
  static const String bill = 'bill';
  static const String budget = 'budget';
  static const String savings = 'savings';

  /// Time to write down what was spent; opens manual entry.
  static const String log = 'log';

  /// `tx:<transaction id>`: a transaction was recorded.
  static const String transaction = 'tx';

  /// A QR payment waits for the user's answer.
  static const String pending = 'pending';
  static const String separator = ':';
}
