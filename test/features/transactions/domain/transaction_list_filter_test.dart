import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/transactions/domain/transaction_list_filter.dart';

void main() {
  TransactionRecord record(
    String id, {
    int amount = 100,
    int day = 9,
    CategoryKind kind = CategoryKind.expense,
    String categoryId = 'food',
    String wallet = 'cash',
    TransactionStatus status = TransactionStatus.paid,
    String? photo,
  }) =>
      TransactionRecord(
        id: id,
        kind: kind,
        amount: amount,
        categoryId: categoryId,
        categoryName: categoryId,
        categoryIcon: categoryId,
        categoryRole: CategoryRole.spending,
        walletId: wallet,
        note: '',
        occurredAt: DateTime(2026, 12, day, 10),
        status: status,
        billPhotoPath: photo,
      );

  final List<TransactionRecord> records = <TransactionRecord>[
    record('a', amount: 50, day: 1),
    record('b', amount: 300, day: 5, kind: CategoryKind.income, categoryId: 'salary', wallet: 'vcb'),
    record('c', amount: 120, day: 9, status: TransactionStatus.pending, photo: 'bills/c.jpg'),
    record('d', amount: 900, day: 20, categoryId: 'home', wallet: 'momo'),
  ];

  List<String> ids(TransactionListFilter filter) => filter.apply(records).map((TransactionRecord r) => r.id).toList();

  test('an empty filter keeps everything, newest first', () {
    expect(const TransactionListFilter().isEmpty, isTrue);
    expect(ids(const TransactionListFilter()), <String>['d', 'c', 'b', 'a']);
  });

  test('each sort orders as named', () {
    expect(ids(const TransactionListFilter(sort: TxSort.oldest)), <String>['a', 'b', 'c', 'd']);
    expect(ids(const TransactionListFilter(sort: TxSort.largest)), <String>['d', 'b', 'c', 'a']);
    expect(ids(const TransactionListFilter(sort: TxSort.smallest)), <String>['a', 'c', 'b', 'd']);
  });

  test('kind, status and photo narrow', () {
    expect(ids(const TransactionListFilter(kind: TxKindFilter.income)), <String>['b']);
    expect(ids(const TransactionListFilter(kind: TxKindFilter.expense)), <String>['d', 'c', 'a']);
    expect(ids(const TransactionListFilter(status: TxStatusFilter.pending)), <String>['c']);
    expect(ids(const TransactionListFilter(bill: TxBillFilter.withPhoto)), <String>['c']);
    expect(ids(const TransactionListFilter(bill: TxBillFilter.withoutPhoto)), <String>['d', 'b', 'a']);
  });

  test('categories and wallets match any of the chosen', () {
    expect(ids(const TransactionListFilter(categoryIds: <String>{'home', 'salary'})), <String>['d', 'b']);
    expect(ids(const TransactionListFilter(walletIds: <String>{'cash'})), <String>['c', 'a']);
  });

  test('amount and day ranges include both ends', () {
    expect(ids(const TransactionListFilter(minAmount: 120, maxAmount: 300)), <String>['c', 'b']);
    expect(ids(TransactionListFilter(from: DateTime(2026, 12, 5), to: DateTime(2026, 12, 9))), <String>['c', 'b']);
  });

  test('groups combine, and each counts once', () {
    const TransactionListFilter filter =
        TransactionListFilter(sort: TxSort.largest, kind: TxKindFilter.expense, minAmount: 100, walletIds: <String>{'cash', 'momo'});

    expect(ids(filter), <String>['d', 'c']);
    expect(filter.activeCount, 4);
  });

  test('another month drops only the day range', () {
    final TransactionListFilter filter = TransactionListFilter(kind: TxKindFilter.income, from: DateTime(2026, 12, 1)).withoutDays();

    expect(filter.from, isNull);
    expect(filter.kind, TxKindFilter.income);
  });

  test('removing a group clears only that group', () {
    const TransactionListFilter filter = TransactionListFilter(kind: TxKindFilter.income, walletIds: <String>{'vcb'}, minAmount: 10);

    expect(filter.activeGroups, <TxFilterGroup>[TxFilterGroup.kind, TxFilterGroup.wallets, TxFilterGroup.amount]);
    expect(filter.without(TxFilterGroup.wallets).activeGroups, <TxFilterGroup>[TxFilterGroup.kind, TxFilterGroup.amount]);
  });
}
