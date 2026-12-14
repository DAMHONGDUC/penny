import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/entities/month_summary.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  TransactionRecord record(int amount, CategoryKind kind, CategoryRole role) => TransactionRecord(
        id: '$amount',
        kind: kind,
        amount: amount,
        categoryId: role.name,
        categoryName: role.name,
        categoryIcon: 'other',
        categoryRole: role,
        walletId: 'cash',
        note: '',
        occurredAt: DateTime(2026, 12, 9),
      );

  test('savings and card payments stay out of spent but lower remaining', () {
    final MonthSummary summary = MonthSummary.of(<TransactionRecord>[
      record(10000000, CategoryKind.income, CategoryRole.spending),
      record(1000000, CategoryKind.expense, CategoryRole.spending),
      record(2000000, CategoryKind.expense, CategoryRole.savings),
      record(500000, CategoryKind.expense, CategoryRole.cardPayment),
    ]);

    expect(summary.spent, 1000000);
    expect(summary.savings, 2000000);
    expect(summary.cardPayments, 500000);
    expect(summary.remaining, 6500000);
  });

  test('Đầu tư is counted apart from the rest of savings; remaining is unchanged', () {
    final TransactionRecord invest = TransactionRecord(
      id: 'invest',
      kind: CategoryKind.expense,
      amount: 2500000,
      categoryId: 'invest',
      categoryName: 'Đầu tư',
      categoryIcon: 'stock',
      categoryRole: CategoryRole.savings,
      walletId: 'cash',
      note: '',
      occurredAt: DateTime(2026, 12, 9),
    );
    final MonthSummary summary = MonthSummary.of(<TransactionRecord>[
      record(10000000, CategoryKind.income, CategoryRole.spending),
      record(1000000, CategoryKind.expense, CategoryRole.savings),
      invest,
    ]);

    expect(summary.savings, 3500000);
    expect(summary.invested, 2500000);
    expect(summary.saved, 1000000);
    expect(summary.remaining, 6500000);
  });

  test('no income gives a zero ratio instead of dividing by zero', () {
    final MonthSummary summary = MonthSummary.of(<TransactionRecord>[record(85000, CategoryKind.expense, CategoryRole.spending)]);

    expect(summary.usedRatio, 0);
    expect(summary.remaining, -85000);
  });
}
