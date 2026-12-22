import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/domain/entities/transaction_record.dart';

/// The daily spending limit (PLAN.md §2.4).
final class BudgetSettings {
  const BudgetSettings({
    this.dailyAmount,
    this.excludedCategoryIds = const <String>{},
    this.notify = true,
    this.alertAt50 = true,
    this.alertAt80 = true,
    this.alertOver = true,
    this.hideAmounts = true,
  });

  final int? dailyAmount;

  /// Left out by the user, on top of categories marked "not in the daily budget".
  final Set<String> excludedCategoryIds;

  /// The master switch: off sends no budget notice, and keeps the thresholds as they were for when it comes back on.
  final bool notify;
  final bool alertAt50;
  final bool alertAt80;
  final bool alertOver;

  /// Lock screen text without amounts.
  final bool hideAmounts;

  bool get isOn => (dailyAmount ?? 0) > 0;

  BudgetSettings copyWith({int? dailyAmount, Set<String>? excludedCategoryIds, bool? notify, bool? alertAt50, bool? alertAt80, bool? alertOver, bool? hideAmounts}) =>
      BudgetSettings(
        dailyAmount: dailyAmount ?? this.dailyAmount,
        excludedCategoryIds: excludedCategoryIds ?? this.excludedCategoryIds,
        notify: notify ?? this.notify,
        alertAt50: alertAt50 ?? this.alertAt50,
        alertAt80: alertAt80 ?? this.alertAt80,
        alertOver: alertOver ?? this.alertOver,
        hideAmounts: hideAmounts ?? this.hideAmounts,
      );
}

/// Today's spending against the limit, and which alerts a save should send.
final class BudgetMath {
  static const int halfPercent = 50;
  static const int warnPercent = 80;
  static const int overPercent = 100;

  /// Quick picks on the budget screen.
  static const List<int> quickPicks = <int>[200000, 300000, 500000, 1000000];

  /// Expenses dated [day] that count: spending, paid or pending, in a category inside the budget.
  static int spentOn(DateTime day, List<TransactionRecord> records, {required Set<String> outOfBudget}) => records
      .where((TransactionRecord r) => counts(r, outOfBudget: outOfBudget) && _sameDay(r.occurredAt, day))
      .fold(0, (int sum, TransactionRecord r) => sum + r.amount);

  static bool counts(TransactionRecord record, {required Set<String> outOfBudget}) =>
      !record.isIncome && record.categoryRole == CategoryRole.spending && !outOfBudget.contains(record.categoryId);

  /// Thresholds crossed by saving [saved], lowest first, given today's records including it. A past date never alerts.
  static List<int> alertsFor({
    required BudgetSettings settings,
    required TransactionRecord saved,
    required List<TransactionRecord> today,
    required Set<String> outOfBudget,
    required Set<int> alreadySent,
    required DateTime now,
  }) {
    final int limit = settings.dailyAmount ?? 0;

    if (!settings.notify || limit <= 0 || !_sameDay(saved.occurredAt, now) || !counts(saved, outOfBudget: outOfBudget)) return const <int>[];
    final int after = spentOn(now, today, outOfBudget: outOfBudget);
    final int before = after - saved.amount;

    return <int>[
      if (settings.alertAt50) halfPercent,
      if (settings.alertAt80) warnPercent,
      if (settings.alertOver) overPercent,
    ].where((int percent) => !alreadySent.contains(percent) && before * 100 < percent * limit && after * 100 >= percent * limit).toList();
  }

  static String dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
