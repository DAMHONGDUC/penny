import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/cloud/transaction_doc.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_place.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../../../helpers/test_database.dart';

void main() {
  const TransactionPlace shop = TransactionPlace(name: 'Phở Thìn', latitude: 21.01845, longitude: 105.8552);
  const TransactionPlace typed = TransactionPlace(name: 'Chợ Bến Thành');
  late AppDatabase db;
  late LocalTransactionRepository repository;

  setUp(() {
    db = TestDatabase.open();
    repository = LocalTransactionRepository(db);
  });
  tearDown(() => db.close());

  TransactionDraft draft({TransactionPlace? place}) => TransactionDraft(
    kind: CategoryKind.expense,
    amount: 65000,
    categoryId: 'food',
    categoryName: 'Food',
    categoryIcon: 'food',
    categoryRole: CategoryRole.spending,
    walletId: 'cash',
    note: '',
    occurredAt: DateTime(2026, 12, 14, 9),
    place: place,
  );

  test('the place is saved, kept by other edits, changed and cleared', () async {
    final String id = await repository.add(draft(place: shop));
    Future<TransactionDraft> saved() async => (await repository.get(id))!.toDraft();

    expect((await saved()).place, shop);
    await repository.update(id, (await saved()).copyWith(amount: 99000));
    await repository.update(id, (await saved()).withCategory('coffee', 'Coffee', 'coffee', CategoryRole.spending, CategoryKind.expense));
    expect((await saved()).place, shop);
    await repository.update(id, (await saved()).copyWith(place: (value: typed)));
    expect((await saved()).place, typed);
    await repository.update(id, (await saved()).copyWith(place: (value: null)));
    expect((await saved()).place, isNull);
  });

  test('a cloud document keeps the place; one from before places reads as none', () {
    final Map<String, Object?> data = TransactionDoc.create(draft(place: shop), DateTime(2026, 12, 14));

    expect(TransactionDoc.read('t1', data).place, shop);
    // Firestore hands a whole-number double back as an int.
    expect(TransactionDoc.read('t1', <String, Object?>{...data, TransactionDoc.latitude: 21}).place?.latitude, 21.0);
    data.removeWhere((String key, _) => <String>{TransactionDoc.placeName, TransactionDoc.latitude, TransactionDoc.longitude}.contains(key));
    expect(TransactionDoc.read('t1', data).place, isNull);
  });
}
