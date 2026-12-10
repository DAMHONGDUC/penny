import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/stats/domain/stats_math.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  TransactionRecord record(int amount, DateTime at, {CategoryKind kind = CategoryKind.expense, CategoryRole role = CategoryRole.spending}) => TransactionRecord(
        id: '$amount$at',
        kind: kind,
        amount: amount,
        categoryId: 'food',
        categoryName: 'Ăn uống',
        categoryIcon: 'food',
        categoryRole: role,
        walletId: 'cash',
        note: '',
        occurredAt: at,
      );

  test('change against last month rounds to whole percent, none without a base', () {
    expect(StatsMath.changePercent(current: 1200000, previous: 1000000), 20);
    expect(StatsMath.changePercent(current: 750000, previous: 1000000), -25);
    expect(StatsMath.changePercent(current: 500000, previous: 0), isNull);
  });

  test('daily totals cover every day of the span and skip income and savings', () {
    final List<int> days = StatsMath.perDay(DateTime(2027, 2), DateTime(2027, 2, 28), <TransactionRecord>[
      record(50000, DateTime(2027, 2, 1, 8)),
      record(30000, DateTime(2027, 2, 1, 20)),
      record(900000, DateTime(2027, 2, 3), kind: CategoryKind.income),
      record(200000, DateTime(2027, 2, 3), role: CategoryRole.savings),
      record(10000, DateTime(2027, 2, 28)),
    ]);

    expect(days.length, 28);
    expect(days.first, 80000);
    expect(days[2], 0);
    expect(days.last, 10000);
  });

  test('trend covers six months ending with the chosen one, across a year', () {
    expect(StatsMath.trendKeys('2027-02'), <String>['2026-09', '2026-10', '2026-11', '2026-12', '2027-01', '2027-02']);
  });

  test('average leaves out empty months', () {
    expect(
      StatsMath.average(const <MonthSpend>[MonthSpend(monthKey: 'a', amount: 0), MonthSpend(monthKey: 'b', amount: 300), MonthSpend(monthKey: 'c', amount: 100)]),
      200,
    );
  });

  test('a long span adds up per month, months with nothing included', () {
    final List<MonthSpend> months = StatsMath.perMonth(DateTime(2026, 10, 15), DateTime(2026, 12, 10), <TransactionRecord>[
      record(40000, DateTime(2026, 10, 20)),
      record(60000, DateTime(2026, 12, 2)),
    ]);

    expect(months.map((MonthSpend m) => m.monthKey), <String>['2026-10', '2026-11', '2026-12']);
    expect(months.map((MonthSpend m) => m.amount), <int>[40000, 0, 60000]);
  });
}
