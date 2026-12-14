import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/platform/home_widget_bridge.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/date_formats.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/month_utils.dart';
import '../../l10n/app_localizations.dart';
import '../budget/providers.dart';
import '../categories/domain/enums/category_enums.dart';
import '../fixed_bills/domain/reminder_planner.dart';
import '../fixed_bills/domain/saved_qr.dart';
import '../fixed_bills/providers.dart';
import '../transactions/domain/entities/month_summary.dart';
import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';

/// Keeps the home screen widget in step with the app: the month, today's budget, the last 7 days, what is due and the
/// latest rows, in the app's language. Draws nothing; sits under the router so it has the localizations. Sample data is never sent.
class HomeWidgetUpdater extends ConsumerStatefulWidget {
  const HomeWidgetUpdater({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetUpdater> createState() => _HomeWidgetUpdaterState();
}

class _HomeWidgetUpdaterState extends ConsumerState<HomeWidgetUpdater> {
  Map<String, Object>? _sent;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool demo = ref.watch(demoDataProvider);
    final String monthKey = MonthUtils.currentKey();
    final MonthSummary? summary = ref.watch(monthSummaryProvider(monthKey)).value;
    final TodayBudget? today = ref.watch(todayBudgetProvider);
    final List<TransactionRecord> month = ref.watch(monthTransactionsProvider(monthKey)).value ?? const <TransactionRecord>[];
    final List<TransactionRecord> week = ref.watch(rangeTransactionsProvider(HomeWidgetValues.weekRange(DateTime.now()))).value ?? const <TransactionRecord>[];
    final List<SavedQr> bills = ref.watch(savedQrsProvider).value ?? const <SavedQr>[];

    if (!demo && summary != null) {
      _send(HomeWidgetValues.of(l10n, summary, today, week: week, recent: month, bills: bills));
    }

    return widget.child;
  }

  void _send(Map<String, Object> values) {
    if (_sent != null && _sameValues(_sent!, values)) return;
    _sent = values;
    unawaited(HomeWidgetBridge.update(values));
  }

  /// [mapEquals] compares lists by identity; the week, due and recent lists are new on every build.
  static bool _sameValues(Map<String, Object> a, Map<String, Object> b) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, Object> entry in a.entries) {
      final Object? other = b[entry.key];
      final Object value = entry.value;
      if (value is List && other is List) {
        if (value.length != other.length) return false;
        for (int i = 0; i < value.length; i++) {
          final Object? x = value[i];
          final Object? y = other[i];
          final bool same = x is Map && y is Map ? mapEquals(x, y) : x == y;
          if (!same) return false;
        }
      } else if (value != other) {
        return false;
      }
    }
    return true;
  }
}

/// What the widget shows, as the native side reads it (`PennySnapshot` in ios/PennyWidget, `PennySnapshot` in the
/// Android widget). Every value is non-null and formatted; lists hold maps of strings and bools only.
abstract final class HomeWidgetValues {
  /// Bars in the week chart, today last.
  static const int weekDays = 7;

  /// Rows under Recent and Coming up.
  static const int recentCount = 3;
  static const int dueCount = 3;

  /// A fixed item due within this many days, or overdue, is listed under Coming up.
  static const int dueAheadDays = 7;

  /// The deep link the widget opens for an app path.
  static String link(String path) => 'penny://app$path';

  /// Midnight six days ago to midnight tomorrow: the last 7 days, today included.
  static (DateTime, DateTime) weekRange(DateTime now) =>
      (DateTime(now.year, now.month, now.day - (weekDays - 1)), DateTime(now.year, now.month, now.day + 1));

  static Map<String, Object> of(
    AppLocalizations l10n,
    MonthSummary summary,
    TodayBudget? today, {
    List<TransactionRecord> week = const <TransactionRecord>[],
    List<TransactionRecord> recent = const <TransactionRecord>[],
    List<SavedQr> bills = const <SavedQr>[],
    DateTime? now,
  }) {
    final DateTime at = now ?? DateTime.now();
    final String suffix = l10n.currencySuffix;
    final int daysLeft = DateUtils.getDaysInMonth(at.year, at.month) - at.day + 1;
    final List<int> perDay = _weekSpending(week, at);
    final int weekMax = perDay.fold(0, math.max);

    return <String, Object>{
      'leftTitle': l10n.widgetLeftTitle,
      'left': '${MoneyUtils.format(summary.remaining)} $suffix',
      'leftOver': summary.remaining < 0,
      'monthUsed': summary.usedRatio,
      'daysLeft': l10n.widgetDaysLeft(daysLeft),
      'perDay': summary.remaining > 0 ? l10n.widgetPerDay(MoneyUtils.format(summary.remaining ~/ daysLeft)) : '',
      'spentTitle': l10n.homeSpent,
      'spent': MoneyUtils.signed(summary.spent, isIncome: false),
      'incomeTitle': l10n.homeIncome,
      'income': MoneyUtils.signed(summary.income, isIncome: true),
      'todayTitle': l10n.budgetHomeToday,
      'today': today == null ? '' : '${MoneyUtils.format(today.spent)} / ${MoneyUtils.format(today.limit)}',
      if (today != null) 'todayProgress': today.limit == 0 ? 1.0 : today.spent / today.limit,
      'todayOver': today?.isOver ?? false,
      'weekTitle': l10n.widgetWeekTitle,
      'week': <double>[for (final int amount in perDay) weekMax == 0 ? 0.0 : amount / weekMax],
      'weekTotal': '${MoneyUtils.format(perDay.fold(0, (int a, int b) => a + b))} $suffix',
      'dueTitle': l10n.widgetDueTitle,
      'dueEmpty': l10n.widgetNothingDue,
      'due': _due(l10n, bills, at),
      'recentTitle': l10n.homeRecentTitle,
      'recentEmpty': l10n.homeEmptyTitle,
      'recent': <Map<String, Object>>[
        for (final TransactionRecord record in recent.take(recentCount))
          <String, Object>{
            'title': record.displayTitle,
            'amount': MoneyUtils.signed(record.amount, isIncome: record.isIncome),
            'income': record.isIncome,
            'fixed': record.isFixedBill,
            'url': link('${AppRoutes.transaction}?${AppRoutes.idParam}=${record.id}'),
          },
      ],
      'scan': l10n.widgetScan,
      'add': l10n.homeQuickManual,
    };
  }

  /// Money out per day over the last 7 days, oldest first; income and savings stay out.
  static List<int> _weekSpending(List<TransactionRecord> records, DateTime now) {
    final DateTime first = weekRange(now).$1;
    final List<int> days = List<int>.filled(weekDays, 0);

    for (final TransactionRecord record in records) {
      if (record.isIncome || record.categoryRole == CategoryRole.savings) continue;
      final DateTime at = record.occurredAt;
      final int index = DateTime(at.year, at.month, at.day).difference(first).inDays;
      if (index >= 0 && index < weekDays) days[index] += record.amount;
    }
    return days;
  }

  /// Unpaid fixed items overdue or due within [dueAheadDays], soonest first.
  static List<Map<String, Object>> _due(AppLocalizations l10n, List<SavedQr> bills, DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime horizon = today.add(const Duration(days: dueAheadDays));
    final List<(SavedQr, DateTime)> due = <(SavedQr, DateTime)>[
      for (final SavedQr bill in bills)
        if (bill.hasDeadline && !ReminderPlanner.paidThisPeriod(bill, now))
          if (ReminderPlanner.nextUnpaidDue(bill, now) case final DateTime date when !date.isAfter(horizon)) (bill, date),
    ]..sort(((SavedQr, DateTime) a, (SavedQr, DateTime) b) => a.$2.compareTo(b.$2));

    return <Map<String, Object>>[
      for (final (SavedQr bill, DateTime date) in due.take(dueCount))
        <String, Object>{
          'title': bill.name,
          'date': date.isBefore(today) ? l10n.fixedOverdue(AppDateFormats.dayShort.format(date)) : l10n.fixedBillDueIn(AppDateFormats.dayShort.format(date)),
          'overdue': date.isBefore(today),
          'amount': bill.amountMode == AmountMode.ask || bill.amount == null ? '' : MoneyUtils.signed(bill.amount!, isIncome: bill.isIncome),
          'income': bill.isIncome,
          'url': link('${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${bill.id}'),
        },
    ];
  }
}
