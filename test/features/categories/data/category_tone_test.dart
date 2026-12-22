import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/theme/app_palette.dart';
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

  test('an ARGB tone is drawn as itself; the palette tones and unknown numbers are not', () {
    expect(CategoryTones.isCustom(0xFF00FF00), isTrue);
    expect(<int?>[null, CategoryTones.teal, CategoryTones.count, 0x00FFFFFF, 0x1FFFFFFFF].where(CategoryTones.isCustom), isEmpty);
    expect(AppPalette.dark.categoryColor('food', tone: 0x8000FF00), const Color(0x8000FF00));
    expect(AppPalette.dark.categoryColor('food', tone: CategoryTones.teal), AppPalette.dark.categoryColors[CategoryTones.teal]);
  });

  test('hex codes: ARGB, opaque RGB, too faint raised to 20%, and nothing else', () {
    expect(CategoryTones.parseHex('80ab12cd'), 0x80AB12CD);
    expect(CategoryTones.parseHex('AB12CD'), 0xFFAB12CD);
    expect(CategoryTones.parseHex('00AB12CD'), 0x33AB12CD);
    expect(<String>['', 'ABC', '1234567', 'ZZZZZZ'].map(CategoryTones.parseHex), everyElement(isNull));
    expect(CategoryTones.hexOf(0x33AB12CD), '33AB12CD');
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
