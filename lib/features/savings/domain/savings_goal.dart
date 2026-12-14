import '../../categories/domain/savings_kinds.dart';
import '../../transactions/domain/entities/transaction_record.dart';

/// The two pots with a monthly goal. Only the Savings category counts as savings; Investing has its own goal.
enum SavingsPot {
  savings,
  invest;

  /// Whether [record] is money put into this pot: matched on the default category, or a category with its icon.
  bool holds(TransactionRecord record) {
    if (record.isIncome) return false;

    return switch (this) {
      SavingsPot.savings => SavingsKinds.isSavings(record.categoryId, record.categoryIcon),
      SavingsPot.invest => SavingsKinds.isInvest(record.categoryId, record.categoryIcon),
    };
  }

  /// The pot a category feeds, by the same rule as [holds]; null for any other category.
  static SavingsPot? ofCategory(String id, String iconKey) {
    if (SavingsKinds.isSavings(id, iconKey)) return SavingsPot.savings;
    if (SavingsKinds.isInvest(id, iconKey)) return SavingsPot.invest;

    return null;
  }
}

/// The monthly targets and their reminder. A target is the same every month; what was put in is the month's
/// transactions in that pot's category, so going past a target is fine.
final class SavingsGoal {
  const SavingsGoal({required this.target, this.investTarget = 0, required this.remindOn, required this.remindMinutes});

  static const SavingsGoal none = SavingsGoal(target: 0, remindOn: true, remindMinutes: defaultRemindMinutes);

  /// 20:00, after work.
  static const int defaultRemindMinutes = 20 * 60;

  /// Reminders run on the first [remindDays] days of a month, until every target set is met.
  static const int remindDays = 7;

  /// The savings target; 0 means none.
  final int target;

  /// The investing target; 0 means none.
  final int investTarget;
  final bool remindOn;
  final int remindMinutes;

  bool get isSet => target > 0 || investTarget > 0;

  int targetOf(SavingsPot pot) => switch (pot) {
        SavingsPot.savings => target,
        SavingsPot.invest => investTarget,
      };

  /// Every target set is reached (or passed) by what each pot holds.
  bool met({required int saved, required int invested}) => (target == 0 || saved >= target) && (investTarget == 0 || invested >= investTarget);

  SavingsGoal copyWith({int? target, int? investTarget, bool? remindOn, int? remindMinutes}) => SavingsGoal(
        target: target ?? this.target,
        investTarget: investTarget ?? this.investTarget,
        remindOn: remindOn ?? this.remindOn,
        remindMinutes: remindMinutes ?? this.remindMinutes,
      );

  SavingsGoal withTarget(SavingsPot pot, int value) => switch (pot) {
        SavingsPot.savings => copyWith(target: value),
        SavingsPot.invest => copyWith(investTarget: value),
      };

  /// When to remind, from [now]: each of the first [remindDays] days of this month still ahead (only while the
  /// targets are not [met]), then those of next month, when the count starts again.
  List<DateTime> remindTimes(DateTime now, {required bool met}) {
    if (!isSet || !remindOn) return const <DateTime>[];
    final int hour = remindMinutes ~/ 60;
    final int minute = remindMinutes % 60;
    final List<DateTime> times = <DateTime>[
      if (!met)
        for (int day = 1; day <= remindDays; day++) DateTime(now.year, now.month, day, hour, minute),
      for (int day = 1; day <= remindDays; day++) DateTime(now.year, now.month + 1, day, hour, minute),
    ];

    return times.where((DateTime at) => at.isAfter(now)).toList();
  }
}
