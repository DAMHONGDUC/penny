import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/transactions/domain/transaction_filter.dart';

void main() {
  TransactionRecord record(String id, {String note = '', String category = 'Ăn uống', String categoryId = 'food', String wallet = 'cash'}) => TransactionRecord(
        id: id,
        kind: CategoryKind.expense,
        amount: 1,
        categoryId: categoryId,
        categoryName: category,
        categoryIcon: categoryId,
        categoryRole: CategoryRole.spending,
        walletId: wallet,
        note: note,
        occurredAt: DateTime(2026, 12, 9),
      );

  final List<TransactionRecord> records = <TransactionRecord>[
    record('a', note: 'Phở bò'),
    record('b', category: 'Đi lại', categoryId: 'transport', wallet: 'vcb'),
    record('c', note: 'Cà phê sáng', wallet: 'momo'),
  ];

  test('accents and case are ignored', () {
    expect(const TransactionFilter(query: 'pho').apply(records).map((TransactionRecord r) => r.id), <String>['a']);
    expect(const TransactionFilter(query: 'DI LAI').apply(records).map((TransactionRecord r) => r.id), <String>['b']);
    expect(const TransactionFilter(query: 'ăn').apply(records).map((TransactionRecord r) => r.id), <String>['a', 'c']);
  });

  test('wallet and category narrow together with the text', () {
    expect(const TransactionFilter(walletId: 'momo').apply(records).map((TransactionRecord r) => r.id), <String>['c']);
    expect(const TransactionFilter(query: 'phe', categoryId: 'transport').apply(records), isEmpty);
  });

  test('an empty filter keeps everything', () {
    expect(const TransactionFilter().isEmpty, isTrue);
    expect(const TransactionFilter().apply(records).length, 3);
  });
}
