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
}
