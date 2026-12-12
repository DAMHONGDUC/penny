import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/stats/domain/spending_breakdown.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  TransactionRecord record(String category, int amount, {CategoryKind kind = CategoryKind.expense, CategoryRole role = CategoryRole.spending}) =>
      TransactionRecord(
        id: '$category-$amount',
        kind: kind,
        amount: amount,
        categoryId: category,
        categoryName: category,
        categoryIcon: category,
        categoryRole: role,
        walletId: 'cash',
        note: '',
        occurredAt: DateTime(2026, 12, 9),
      );

  test('groups spending by category, largest first, with shares', () {
    final SpendingBreakdown breakdown = SpendingBreakdown.of(<TransactionRecord>[
      record('food', 100000),
      record('transport', 50000),
      record('food', 50000),
    ]);

    expect(breakdown.total, 200000);
    expect(breakdown.slices.map((CategorySpend slice) => slice.categoryId), <String>['food', 'transport']);
    expect(breakdown.slices.first.share, 0.75);
  });

  test('income, savings and card payments are not spending', () {
    final SpendingBreakdown breakdown = SpendingBreakdown.of(<TransactionRecord>[
      record('salary', 9000000, kind: CategoryKind.income),
      record('savings', 1000000, role: CategoryRole.savings),
      record('card_payment', 2000000, role: CategoryRole.cardPayment),
    ]);

    expect(breakdown.total, 0);
    expect(breakdown.slices, isEmpty);
  });
}
