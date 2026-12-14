import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';

import '../../helpers/test_database.dart';

SavedQr bill(String id, {int useCount = 0}) => SavedQr(
  id: id,
  kind: CategoryKind.expense,
  name: id,
  iconKey: 'housing',
  payload: '',
  payeeName: '',
  amountMode: AmountMode.ask,
  categoryId: 'housing',
  walletId: 'cash',
  repeat: BillRepeat.monthly,
  dueDay: 5,
  useCount: useCount,
  createdAt: DateTime(2026),
);

void main() {
  late AppDatabase db;
  late LocalSavedQrRepository repo;

  setUp(() async {
    db = TestDatabase.open();
    await TestDatabase.dropStarterBills(db);
    repo = LocalSavedQrRepository(db);
  });

  tearDown(() => db.close());

  Future<List<String>> ids() async => (await repo.watchAll().first).map((SavedQr b) => b.id).toList();

  test('before any reorder the list is most used first', () async {
    await repo.save(bill('a'));
    await repo.save(bill('b', useCount: 3));

    expect(await ids(), <String>['b', 'a']);
  });

  test('the dragged order wins, and an item added later goes to the end', () async {
    await repo.save(bill('a'));
    await repo.save(bill('b', useCount: 3));
    await repo.save(bill('c', useCount: 1));
    await repo.reorder(<String>['a', 'c', 'b']);
    await repo.save(bill('d', useCount: 9));

    expect(await ids(), <String>['a', 'c', 'b', 'd']);
  });

  test('saving an edited item keeps its place', () async {
    await repo.save(bill('a'));
    await repo.save(bill('b'));
    await repo.reorder(<String>['b', 'a']);
    await repo.save(bill('b', useCount: 5).copyWith(name: 'renamed'));
    await repo.markPaid('a', '2026-12');

    expect(await ids(), <String>['b', 'a']);
  });
}
