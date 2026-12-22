import '../../../core/utils/month_utils.dart';
import 'saved_qr.dart';

enum ReminderKind { before, due, overdue }

/// One local notification to schedule.
final class ReminderAlert {
  const ReminderAlert({required this.savedQrId, required this.at, required this.kind, required this.period, required this.dueDate});

  final String savedQrId;
  final DateTime at;
  final ReminderKind kind;

  /// yyyy-MM of the due date; "Paid" marks this period.
  final String period;
  final DateTime dueDate;
}

/// Works out which bill reminders to schedule (PLAN.md §2.8). Pure: the scheduler hands the result to the OS.
final class ReminderPlanner {
  /// iOS keeps at most 64 pending local notifications per app.
  static const int platformCap = 64;

  /// Left free for the daily budget alerts (PLAN.md §2.4).
  static const int budgetReserve = 4;

  /// Left free for the daily spending log nudges, one slot each since they repeat.
  static const int logReserve = 3;

  /// Per bill, so ten bills leave room for the budget.
  static const int perBill = 2;

  /// Overdue reminders stop after this many mornings.
  static const int overdueDays = 7;

  /// How far ahead to look for the next unpaid due date.
  static const int lookAheadMonths = 15;

  static List<ReminderAlert> planAll(List<SavedQr> bills, DateTime now) {
    final List<ReminderAlert> all = <ReminderAlert>[for (final SavedQr bill in bills) ...plan(bill, now)]
      ..sort((ReminderAlert a, ReminderAlert b) => a.at.compareTo(b.at));

    return all.take(platformCap - budgetReserve - logReserve).toList();
  }

  /// The next [perBill] alerts for [bill] after [now], skipping paid periods.
  static List<ReminderAlert> plan(SavedQr bill, DateTime now) {
    if (!bill.hasDeadline || !bill.remindOn) return const <ReminderAlert>[];
    final List<ReminderAlert> alerts = <ReminderAlert>[];

    for (final DateTime due in dueDates(bill, from: DateTime(now.year, now.month - 1))) {
      final String period = MonthUtils.keyOf(due);

      if (_isPaid(bill, period)) continue;
      alerts.addAll(_alertsFor(bill, due, period).where((ReminderAlert alert) => alert.at.isAfter(now)));
      if (alerts.length >= perBill) break;
    }
    alerts.sort((ReminderAlert a, ReminderAlert b) => a.at.compareTo(b.at));

    return alerts.take(perBill).toList();
  }

  /// The earliest due date not yet paid, looking back one month so an overdue bill still shows.
  static DateTime? nextUnpaidDue(SavedQr bill, DateTime now) => dueDates(bill, from: DateTime(now.year, now.month - 1))
      .where((DateTime due) => !_isPaid(bill, MonthUtils.keyOf(due)))
      .firstOrNull;

  /// The current period is paid.
  static bool paidThisPeriod(SavedQr bill, DateTime now) => _isPaid(bill, MonthUtils.keyOf(now));

  /// Due dates from the month of [from] on, in order.
  static List<DateTime> dueDates(SavedQr bill, {required DateTime from}) {
    switch (bill.repeat) {
      case BillRepeat.none:
        return const <DateTime>[];
      case BillRepeat.once:
        final DateTime? date = bill.dueDate;

        return date == null ? const <DateTime>[] : <DateTime>[DateTime(date.year, date.month, date.day)];
      case BillRepeat.monthly:
      case BillRepeat.quarterly:
        final int? day = bill.dueDay;

        if (day == null) return const <DateTime>[];
        final int anchorMonth = (bill.dueDate ?? bill.createdAt).month;

        return <DateTime>[
          for (int i = 0; i < lookAheadMonths; i++)
            if (bill.repeat == BillRepeat.monthly || (from.month + i - anchorMonth) % 3 == 0) clampedDay(from.year, from.month + i, day),
        ];
    }
  }

  /// Day [day] of the month, or its last day when the month is shorter.
  static DateTime clampedDay(int year, int month, int day) {
    final int lastDay = DateTime(year, month + 1, 0).day;

    return DateTime(year, month, day > lastDay ? lastDay : day);
  }

  static bool _isPaid(SavedQr bill, String period) {
    final String? paid = bill.lastPaidPeriod;

    return paid != null && period.compareTo(paid) <= 0;
  }

  static List<ReminderAlert> _alertsFor(SavedQr bill, DateTime due, String period) {
    final Duration time = Duration(minutes: bill.remindMinutes);

    return <ReminderAlert>[
      for (final int offset in bill.remindOffsets)
        ReminderAlert(
          savedQrId: bill.id,
          at: DateTime(due.year, due.month, due.day - offset).add(time),
          kind: offset == 0 ? ReminderKind.due : ReminderKind.before,
          period: period,
          dueDate: due,
        ),
      if (bill.remindOverdue)
        for (int day = 1; day <= overdueDays; day++)
          ReminderAlert(
            savedQrId: bill.id,
            at: DateTime(due.year, due.month, due.day + day).add(time),
            kind: ReminderKind.overdue,
            period: period,
            dueDate: due,
          ),
    ];
  }
}
