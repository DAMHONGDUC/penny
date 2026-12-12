import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/receipt/domain/parsed_receipt.dart';
import 'package:penny/features/receipt/domain/receipt_matcher.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 9, 15);

  TransactionRecord pending(String id, int amount, DateTime at) => TransactionRecord(
        id: id,
        kind: CategoryKind.expense,
        amount: amount,
        categoryId: 'food',
        categoryName: 'Ăn uống',
        categoryIcon: 'food',
        categoryRole: CategoryRole.spending,
        walletId: 'vcb',
        note: '',
        occurredAt: at,
        status: TransactionStatus.pending,
      );

  test('no pending payment of that amount: no match', () {
    const ParsedReceipt receipt = ParsedReceipt(bank: 'vcb', amount: 50000);

    expect(ReceiptMatcher.match(receipt, <TransactionRecord>[pending('a', 85000, now)], now), isEmpty);
  });

  test('a printed time matches within 15 minutes only', () {
    final ParsedReceipt receipt = ParsedReceipt(bank: 'vcb', amount: 85000, time: DateTime(2026, 12, 9, 14, 30));
    final List<TransactionRecord> found = ReceiptMatcher.match(
      receipt,
      <TransactionRecord>[pending('near', 85000, DateTime(2026, 12, 9, 14, 20)), pending('far', 85000, DateTime(2026, 12, 9, 13, 50))],
      now,
    );

    expect(found.map((TransactionRecord r) => r.id), <String>['near']);
  });

  test('no printed time: every same-amount payment of the last 24 hours, for the user to pick', () {
    const ParsedReceipt receipt = ParsedReceipt(bank: 'vcb', amount: 85000);
    final List<TransactionRecord> found = ReceiptMatcher.match(
      receipt,
      <TransactionRecord>[pending('a', 85000, DateTime(2026, 12, 9, 9)), pending('b', 85000, DateTime(2026, 12, 8, 20)), pending('old', 85000, DateTime(2026, 12, 7, 9))],
      now,
    );

    expect(found.map((TransactionRecord r) => r.id), <String>['a', 'b']);
  });
}
