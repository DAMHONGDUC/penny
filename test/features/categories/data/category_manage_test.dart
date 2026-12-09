import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/data/repositories/local_category_repository.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalCategoryRepository repository;

  Future<List<Category>> month(String key, {bool includeHidden = false}) async {
    await repository.ensureMonth(key);

    return repository.watchMonth(key, CategoryKind.expense, includeHidden: includeHidden).first;
  }

  setUp(() async {
    db = TestDatabase.open();
    repository = LocalCategoryRepository(db);
    await repository.ensureMonth('2026-12');
  });

  tearDown(() => db.close());

  test('a hidden category leaves the picker this month and next, but stays on the manage list', () async {
    await repository.update(monthKey: '2026-12', id: 'dating', hidden: true);

    expect((await month('2026-12')).map((Category c) => c.id), isNot(contains('dating')));
    expect((await month('2027-01')).map((Category c) => c.id), isNot(contains('dating')));
    expect((await month('2027-01', includeHidden: true)).map((Category c) => c.id), contains('dating'));
  });

  test('a rename does not reach back into earlier months', () async {
    await repository.ensureMonth('2026-11');
    await repository.update(monthKey: '2026-12', id: 'food', name: 'Ăn ngoài', iconKey: 'coffee');

    expect((await month('2026-11')).firstWhere((Category c) => c.id == 'food').name, 'Ăn uống');
    expect((await month('2026-12')).firstWhere((Category c) => c.id == 'food').iconKey, 'coffee');
    expect((await month('2027-01')).firstWhere((Category c) => c.id == 'food').name, 'Ăn ngoài');
  });

  test('a new order holds for later months', () async {
    final List<String> ids = (await month('2026-12')).map((Category c) => c.id).toList();
    final List<String> reversed = ids.reversed.toList();

    await repository.reorder(monthKey: '2026-12', orderedIds: reversed);

    expect((await month('2026-12')).map((Category c) => c.id), reversed);
    expect((await month('2027-01')).map((Category c) => c.id), reversed);
  });

  test('restore defaults brings back hidden categories and default names', () async {
    await repository.update(monthKey: '2026-12', id: 'food', name: 'X', hidden: true);
    await repository.restoreDefaults('2026-12');

    final Category food = (await month('2026-12')).firstWhere((Category c) => c.id == 'food');

    expect(food.name, 'Ăn uống');
    expect(food.hidden, isFalse);
  });
}
