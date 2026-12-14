import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/category_suggest.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

Category _category(String id) =>
    Category(id: id, name: id, iconKey: id, kind: CategoryKind.expense, role: CategoryRole.spending, sortOrder: 0, inDailyBudget: true);

TransactionRecord _past(String categoryId, {String title = '', int day = 1}) => TransactionRecord(
  id: '$categoryId-$day',
  kind: CategoryKind.expense,
  amount: 1000,
  categoryId: categoryId,
  categoryName: categoryId,
  categoryIcon: categoryId,
  categoryRole: CategoryRole.spending,
  walletId: 'cash',
  note: '',
  title: title,
  occurredAt: DateTime(2026, 12, day),
);

void main() {
  final List<Category> categories = <Category>[_category('food'), _category('fuel'), _category('rent')];

  test('the title picks the category of its latest past transaction', () {
    final List<TransactionRecord> history = <TransactionRecord>[
      _past('food', title: 'Highlands', day: 1),
      _past('fuel', title: ' highlands ', day: 5),
    ];

    expect(CategorySuggest.forTitle(history, 'HIGHLANDS', categories)?.id, 'fuel');
    expect(CategorySuggest.forTitle(history, 'Other', categories), isNull);
    expect(CategorySuggest.forTitle(history, '  ', categories), isNull);
  });

  test('a category no longer offered is not suggested', () {
    expect(CategorySuggest.forTitle(<TransactionRecord>[_past('gone', title: 'Taxi')], 'Taxi', categories), isNull);
  });

  test('chips are ordered by use, unused ones keep their order', () {
    final List<TransactionRecord> history = <TransactionRecord>[_past('rent'), _past('rent', day: 2), _past('fuel')];

    expect(CategorySuggest.byUse(history, categories).map((Category c) => c.id), <String>['rent', 'fuel', 'food']);
  });

  group('slots', () {
    final List<Category> ranked = <Category>[for (final String id in <String>['a', 'b', 'c', 'd', 'e']) _category(id)];

    test('the first call takes the ranked order', () {
      expect(CategorySuggest.slots(previous: null, ranked: ranked, selectedId: null, count: 3), <String>['a', 'b', 'c']);
    });

    test('a new ranking never moves a tile that has a slot', () {
      final List<Category> reranked = <Category>[ranked[2], ranked[0], ranked[1], ranked[3], ranked[4]];

      expect(CategorySuggest.slots(previous: <String>['a', 'b', 'c'], ranked: reranked, selectedId: 'b', count: 3), <String>['a', 'b', 'c']);
    });

    test('a pick outside the slots takes the last one, the others stay', () {
      expect(CategorySuggest.slots(previous: <String>['a', 'b', 'c'], ranked: ranked, selectedId: 'e', count: 3), <String>['a', 'b', 'e']);
      expect(CategorySuggest.slots(previous: <String>['a', 'b', 'e'], ranked: ranked, selectedId: 'd', count: 3), <String>['a', 'b', 'd']);
    });

    test('a category gone from the list is refilled in rank order', () {
      final List<Category> without = <Category>[ranked[0], ranked[2], ranked[3], ranked[4]];

      expect(CategorySuggest.slots(previous: <String>['a', 'b', 'c'], ranked: without, selectedId: null, count: 3), <String>['a', 'c', 'd']);
    });

    test('fewer categories than slots fills what there is', () {
      expect(CategorySuggest.slots(previous: null, ranked: ranked.take(2).toList(), selectedId: 'b', count: 3), <String>['a', 'b']);
    });
  });
}
