import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/budget/domain/budget.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 9, 18);
  const BudgetSettings settings = BudgetSettings(dailyAmount: 500000);

  TransactionRecord spend(String id, int amount, {String category = 'food', DateTime? at, TransactionStatus status = TransactionStatus.paid}) => TransactionRecord(
        id: id,
        kind: CategoryKind.expense,
        amount: amount,
        categoryId: category,
        categoryName: category,
        categoryIcon: category,
        categoryRole: CategoryRole.spending,
        walletId: 'cash',
        note: '',
        occurredAt: at ?? now,
        status: status,
      );

  List<int> alerts(List<TransactionRecord> today, {Set<int> sent = const <int>{}, Set<String> out = const <String>{}}) => BudgetMath.alertsFor(
        settings: settings,
        saved: today.last,
        today: today,
        outOfBudget: out,
        alreadySent: sent,
        now: now,
      );

  test('79% to 81% sends the 80% alert once; the next save sends nothing', () {
    final List<TransactionRecord> first = <TransactionRecord>[spend('a', 395000), spend('b', 10000)];

    expect(alerts(first), <int>[80]);
    expect(alerts(<TransactionRecord>[...first, spend('c', 5000)], sent: <int>{80}), isEmpty);
  });

  test('one save across every line crosses them all', () {
    expect(alerts(<TransactionRecord>[spend('a', 100000), spend('b', 450000)]), <int>[50, 80, 100]);
  });

  test('excluded categories do not count', () {
    expect(alerts(<TransactionRecord>[spend('rent', 4000000, category: 'housing')], out: <String>{'housing'}), isEmpty);
  });

  test('a past-date entry never alerts', () {
    expect(alerts(<TransactionRecord>[spend('old', 900000, at: DateTime(2026, 12, 8, 12))]), isEmpty);
  });

  test('pending QR payments count as spent today', () {
    expect(BudgetMath.spentOn(now, <TransactionRecord>[spend('p', 120000, status: TransactionStatus.pending)], outOfBudget: const <String>{}), 120000);
  });

  test('day keys are zero padded', () {
    expect(BudgetMath.dayKey(DateTime(2027, 1, 5)), '2027-01-05');
  });

  test('notices off sends nothing, though both points stay on', () {
    final List<TransactionRecord> today = <TransactionRecord>[spend('a', 100000), spend('b', 450000)];

    expect(
      BudgetMath.alertsFor(settings: settings.copyWith(notify: false), saved: today.last, today: today, outOfBudget: const <String>{}, alreadySent: const <int>{}, now: now),
      isEmpty,
    );
  });
}
