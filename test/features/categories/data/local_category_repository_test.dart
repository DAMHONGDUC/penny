import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/data/default_categories.dart';
import 'package:penny/features/categories/data/repositories/local_category_repository.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalCategoryRepository repository;

  const String december = '2026-12';
  const String january = '2027-01';
  const String february = '2027-02';

  setUp(() {
    db = TestDatabase.open();
    repository = LocalCategoryRepository(db);
  });

  tearDown(() => db.close());

  Future<List<String>> namesIn(String month) async {
    final List<Category> categories = await repository.watchMonth(month, CategoryKind.expense).first;

    return categories.map((Category c) => c.name).toList();
  }

  Future<String> addTravel(CategoryScope scope) => repository.add(
        monthKey: december,
        name: 'Du lịch',
        iconKey: 'travel',
        kind: CategoryKind.expense,
        inDailyBudget: true,
        scope: scope,
      );

  test('ensureMonth copies every default once, however often it runs', () async {
    await repository.ensureMonth(december);
    await repository.ensureMonth(december);

    final List<MonthCategoryRow> rows = await db.select(db.monthCategories).get();
    final List<MonthRow> months = await db.select(db.months).get();

    expect(rows, hasLength(DefaultCategories.all.length));
    expect(months, hasLength(1));
  });

  test('a category added for this month and later appears in the next month', () async {
    await repository.ensureMonth(december);
    await addTravel(CategoryScope.thisMonthAndLater);
    await repository.ensureMonth(january);

    expect(await namesIn(december), contains('Du lịch'));
    expect(await namesIn(january), contains('Du lịch'));
  });

  test('a category added for this month only is gone next month', () async {
    await repository.ensureMonth(december);
    await addTravel(CategoryScope.thisMonthOnly);
    await repository.ensureMonth(january);

    expect(await namesIn(december), contains('Du lịch'));
    expect(await namesIn(january), isNot(contains('Du lịch')));
  });

  test('this month and later also reaches months already initialized after it', () async {
    await repository.ensureMonth(december);
    await repository.ensureMonth(february);
    await addTravel(CategoryScope.thisMonthAndLater);

    expect(await namesIn(february), contains('Du lịch'));
  });

  test('a new category goes to the end of its kind and keeps one id across months', () async {
    await repository.ensureMonth(december);
    final String id = await addTravel(CategoryScope.thisMonthAndLater);
    await repository.ensureMonth(january);

    final List<Category> december_ = await repository.watchMonth(december, CategoryKind.expense).first;
    final List<Category> january_ = await repository.watchMonth(january, CategoryKind.expense).first;

    expect(december_.last.id, id);
    expect(january_.last.id, id);
  });
}
