import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/fixed_bills/domain/reminder_planner.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';

void main() {
  SavedQr bill({String id = 'rent', BillRepeat repeat = BillRepeat.monthly, int? dueDay = 5, String? lastPaid, bool overdue = true, DateTime? dueDate}) => SavedQr(
        id: id,
        name: 'Tiền nhà',
        iconKey: 'housing',
        payload: '',
        payeeName: '',
        amountMode: AmountMode.fixed,
        categoryId: 'housing',
        walletId: 'vcb',
        repeat: repeat,
        dueDay: dueDay,
        dueDate: dueDate,
        remindOverdue: overdue,
        lastPaidPeriod: lastPaid,
        createdAt: DateTime(2026, 1, 1),
      );

  test('day 31 lands on the last day of short months', () {
    expect(ReminderPlanner.clampedDay(2027, 2, 31), DateTime(2027, 2, 28));
    expect(ReminderPlanner.clampedDay(2028, 2, 31), DateTime(2028, 2, 29));
    expect(ReminderPlanner.clampedDay(2026, 4, 31), DateTime(2026, 4, 30));
  });

  test('the next two alerts are the day before and the due day at 09:00', () {
    final List<ReminderAlert> alerts = ReminderPlanner.plan(bill(), DateTime(2026, 12, 1, 10));

    expect(alerts.map((ReminderAlert a) => a.at), <DateTime>[DateTime(2026, 12, 4, 9), DateTime(2026, 12, 5, 9)]);
    expect(alerts.map((ReminderAlert a) => a.kind), <ReminderKind>[ReminderKind.before, ReminderKind.due]);
  });

  test('a paid period is skipped: next alerts move to the next month', () {
    final List<ReminderAlert> alerts = ReminderPlanner.plan(bill(lastPaid: '2026-12'), DateTime(2026, 12, 1, 10));

    expect(alerts.first.period, '2027-01');
    expect(alerts.first.at, DateTime(2027, 1, 4, 9));
  });

  test('an unpaid bill past its day repeats each morning, at most 7 days', () {
    final List<ReminderAlert> day3 = ReminderPlanner.plan(bill(), DateTime(2026, 12, 8, 10));
    final List<ReminderAlert> day8 = ReminderPlanner.plan(bill(), DateTime(2026, 12, 12, 10));

    expect(day3.first.kind, ReminderKind.overdue);
    expect(day3.first.at, DateTime(2026, 12, 9, 9));
    expect(day8.every((ReminderAlert a) => a.period == '2027-01'), isTrue);
  });

  test('no deadline, no reminders', () {
    expect(ReminderPlanner.plan(bill(dueDay: null), DateTime(2026, 12, 1)), isEmpty);
    expect(ReminderPlanner.plan(bill(repeat: BillRepeat.none), DateTime(2026, 12, 1)), isEmpty);
  });

  test('quarterly follows the anchor month', () {
    final List<DateTime> dues = ReminderPlanner.dueDates(bill(repeat: BillRepeat.quarterly, dueDate: DateTime(2026, 3, 10)), from: DateTime(2026, 11));

    expect(dues.take(3), <DateTime>[DateTime(2026, 12, 5), DateTime(2027, 3, 5), DateTime(2027, 6, 5)]);
  });

  test('a one-off date gives its alerts and nothing after', () {
    final List<ReminderAlert> alerts = ReminderPlanner.plan(bill(repeat: BillRepeat.once, dueDate: DateTime(2026, 12, 20), overdue: false), DateTime(2026, 12, 1));

    expect(alerts.map((ReminderAlert a) => a.at), <DateTime>[DateTime(2026, 12, 19, 9), DateTime(2026, 12, 20, 9)]);
  });

  test('all bills together stay under the 64 cap with room for the budget', () {
    final List<SavedQr> bills = <SavedQr>[for (int i = 0; i < 40; i++) bill(id: 'b$i', dueDay: 1 + i % 28)];
    final List<ReminderAlert> alerts = ReminderPlanner.planAll(bills, DateTime(2026, 12, 1));

    expect(alerts.length, ReminderPlanner.platformCap - ReminderPlanner.budgetReserve - ReminderPlanner.logReserve);
    expect(alerts.first.at.isBefore(alerts.last.at), isTrue);
  });

  test('the master switch off plans nothing, whatever days are picked', () {
    expect(ReminderPlanner.plan(bill().copyWith(remindOn: false), DateTime(2026, 12, 1, 10)), isEmpty);
  });
}
