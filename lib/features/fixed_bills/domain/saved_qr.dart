/// How the confirm screen fills the amount (PLAN.md §2.8).
enum AmountMode {
  /// Same every month (rent).
  fixed,

  /// Last month's amount, edited by the user (electricity).
  last,

  /// Always asked.
  ask,
}

enum BillRepeat { monthly, quarterly, once, none }

/// A fixed bill: a payment code paid again and again, with its deadline and reminders.
final class SavedQr {
  const SavedQr({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.payload,
    required this.payeeName,
    required this.amountMode,
    required this.categoryId,
    required this.walletId,
    required this.repeat,
    required this.createdAt,
    this.amount,
    this.dueDay,
    this.dueDate,
    this.remindOn = true,
    this.remindOffsets = defaultOffsets,
    this.remindMinutes = defaultRemindMinutes,
    this.remindOverdue = true,
    this.lastPaidPeriod,
    this.useCount = 0,
  });

  /// 1 day before and on the due day.
  static const List<int> defaultOffsets = <int>[1, 0];

  /// 09:00.
  static const int defaultRemindMinutes = 9 * 60;

  final String id;
  final String name;
  final String iconKey;
  final String payload;

  /// The payee as the code names it; empty when it does not. Bank and account, if any, are read from [payload].
  final String payeeName;
  final AmountMode amountMode;
  final int? amount;
  final String categoryId;
  final String walletId;
  final BillRepeat repeat;

  /// 1–31 for monthly and quarterly; a day past the month's end means its last day.
  final int? dueDay;

  /// For [BillRepeat.once]; for quarterly its month anchors the cycle.
  final DateTime? dueDate;
  /// The master switch: off schedules no reminder, and keeps the days, time and overdue option for when it comes back on.
  final bool remindOn;
  final List<int> remindOffsets;
  final int remindMinutes;
  final bool remindOverdue;

  /// yyyy-MM of the last period marked paid; it and every earlier period count as paid.
  final String? lastPaidPeriod;
  final int useCount;
  final DateTime createdAt;

  bool get hasDeadline => switch (repeat) {
        BillRepeat.monthly || BillRepeat.quarterly => dueDay != null,
        BillRepeat.once => dueDate != null,
        BillRepeat.none => false,
      };

  /// The bill after [period] is paid: the latest period kept, one more use, and for a `last`-mode bill the amount paid.
  SavedQr paidFor(String period, {int? amount}) {
    final String? paid = lastPaidPeriod;

    return copyWith(
      lastPaidPeriod: paid != null && paid.compareTo(period) > 0 ? paid : period,
      useCount: useCount + 1,
      amount: amountMode == AmountMode.last && amount != null ? amount : null,
    );
  }

  SavedQr copyWith({
    String? name,
    String? iconKey,
    String? payload,
    String? payeeName,
    AmountMode? amountMode,
    int? amount,
    String? categoryId,
    String? walletId,
    BillRepeat? repeat,
    int? dueDay,
    DateTime? dueDate,
    bool? remindOn,
    List<int>? remindOffsets,
    int? remindMinutes,
    bool? remindOverdue,
    String? lastPaidPeriod,
    int? useCount,
  }) =>
      SavedQr(
        id: id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        payload: payload ?? this.payload,
        payeeName: payeeName ?? this.payeeName,
        amountMode: amountMode ?? this.amountMode,
        amount: amount ?? this.amount,
        categoryId: categoryId ?? this.categoryId,
        walletId: walletId ?? this.walletId,
        repeat: repeat ?? this.repeat,
        dueDay: dueDay ?? this.dueDay,
        dueDate: dueDate ?? this.dueDate,
        remindOn: remindOn ?? this.remindOn,
        remindOffsets: remindOffsets ?? this.remindOffsets,
        remindMinutes: remindMinutes ?? this.remindMinutes,
        remindOverdue: remindOverdue ?? this.remindOverdue,
        lastPaidPeriod: lastPaidPeriod ?? this.lastPaidPeriod,
        useCount: useCount ?? this.useCount,
        createdAt: createdAt,
      );
}
