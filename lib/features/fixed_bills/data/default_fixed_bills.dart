import '../../../core/l10n/seed_l10n.dart';
import '../../../core/utils/month_utils.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../domain/reminder_planner.dart';

/// One fixed item seeded on first launch: monthly, amount asked each time, paid from cash. Ids are fixed.
final class DefaultFixedBill {
  const DefaultFixedBill(this.id, this.name, this.iconKey, this.kind, this.categoryId, this.dueDay);

  final String id;
  final String name;
  final String iconKey;
  final CategoryKind kind;
  final String categoryId;
  final int dueDay;

  /// The month before the first due date on or after [now]: a fresh item never starts overdue.
  String paidThrough(DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime due = ReminderPlanner.clampedDay(now.year, now.month, dueDay);
    final String firstDue = today.isAfter(due) ? MonthUtils.next(MonthUtils.keyOf(now)) : MonthUtils.keyOf(now);

    return MonthUtils.previous(firstDue);
  }
}

/// The fixed items a new user starts with: salary in, rent and its utilities out.
final class DefaultFixedBills {
  static final List<DefaultFixedBill> all = <DefaultFixedBill>[
    DefaultFixedBill('seed_salary', SeedL10n.text.seedBillSalary, 'salary', CategoryKind.income, 'salary', 5),
    DefaultFixedBill('seed_rent', SeedL10n.text.seedBillRent, 'housing', CategoryKind.expense, 'housing', 5),
    DefaultFixedBill('seed_rent_utilities', SeedL10n.text.seedBillRentUtilities, 'bills', CategoryKind.expense, 'bills', 10),
  ];
}
