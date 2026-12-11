import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/theme/category_tone.dart';
import 'package:penny/features/categories/data/repositories/local_category_repository.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';

import '../../../helpers/test_database.dart';

void main() {
  const String month = '2026-12';
  late AppDatabase db;
  late LocalCategoryRepository repository;

  setUp(() async {
    db = TestDatabase.open();
    repository = LocalCategoryRepository(db);
    await repository.ensureMonth(month);
  });

  tearDown(() => db.close());

  Future<Category> find(String id) async =>
      (await repository.watchMonth(month, CategoryKind.expense, includeHidden: true).first).firstWhere((Category c) => c.id == id);

  test('a picked tone wins; no tone, or one out of range, follows the icon', () {
    expect(CategoryTones.resolve('food', CategoryTones.blue), CategoryTones.blue);
    expect(CategoryTones.resolve('food', null), CategoryTones.orange);
    expect(CategoryTones.resolve('food', CategoryTones.count), CategoryTones.orange);
  });

  test('a new category keeps the colour picked for it', () async {
    final String id = await repository.add(
      monthKey: month,
      name: 'Du lịch',
      iconKey: 'travel',
      kind: CategoryKind.expense,
      inDailyBudget: true,
      scope: CategoryScope.thisMonthAndLater,
      tone: CategoryTones.teal,
    );

    expect((await find(id)).tone, CategoryTones.teal);
  });

  test('changing only the icon keeps the picked colour; restoring defaults clears it', () async {
    await repository.update(monthKey: month, id: 'food', tone: CategoryTones.violet);
    await repository.update(monthKey: month, id: 'food', iconKey: 'coffee');

    expect((await find('food')).tone, CategoryTones.violet);

    await repository.restoreDefaults(month);

    expect((await find('food')).tone, isNull);
  });
}
