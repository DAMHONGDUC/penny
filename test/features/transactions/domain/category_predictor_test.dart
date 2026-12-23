import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/data/default_categories.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/category_predictor.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/core/constants/vietnamese_text.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 23, 8);

  Category category(String id, [String? name]) =>
      Category(id: id, name: name ?? id, iconKey: id, kind: CategoryKind.expense, role: CategoryRole.spending, sortOrder: 0, inDailyBudget: true);

  TransactionRecord past(String categoryId, String title, {int daysAgo = 1, int amount = 40000, int hour = 8}) => TransactionRecord(
    id: '$categoryId-$title-$daysAgo',
    kind: CategoryKind.expense,
    amount: amount,
    categoryId: categoryId,
    categoryName: categoryId,
    categoryIcon: categoryId,
    categoryRole: CategoryRole.spending,
    walletId: 'cash',
    note: '',
    title: title,
    occurredAt: DateTime(now.year, now.month, now.day - daysAgo, hour),
  );

  final List<Category> all = <Category>[
    for (final DefaultCategory c in DefaultCategories.all)
      if (c.kind == CategoryKind.expense && !DefaultCategories.catchAllIds.contains(c.id)) category(c.id, c.name),
  ];

  String? predict(String title, {List<TransactionRecord> history = const <TransactionRecord>[], int? amount, List<Category>? categories}) =>
      CategoryPredictor.predict(title: title, history: history, categories: categories ?? all, at: now, amount: amount)?.id;

  group('history', () {
    test('accents, case and extra words do not matter', () {
      final List<TransactionRecord> history = <TransactionRecord>[past('entertainment', 'Cà phê')];

      expect(predict('ca phe sang', history: history), 'entertainment');
      expect(predict('CÀ PHÊ', history: history), 'entertainment');
      expect(predict('Cà phê', history: <TransactionRecord>[past('entertainment', 'cà phê với Lan')]), 'entertainment');
    });

    test('a shared syllable is not the same thing', () {
      expect(CategoryPredictor.fromHistory(title: 'ăn sáng', history: <TransactionRecord>[past('coffee', 'cà phê sáng')], categories: all, at: now), isNull);
      expect(CategoryPredictor.fromHistory(title: 'tiền nhà', history: <TransactionRecord>[past('electric', 'tiền điện')], categories: all, at: now), isNull);
    });

    test('newer habits weigh more', () {
      final List<TransactionRecord> history = <TransactionRecord>[past('food', 'Lan', daysAgo: 300), past('food', 'Lan', daysAgo: 280), past('gifts', 'Lan', daysAgo: 3)];

      expect(predict('Lan', history: history), 'gifts');
    });

    test('amount and hour settle a tie', () {
      final List<TransactionRecord> history = <TransactionRecord>[past('food', 'Circle K', amount: 30000, hour: 8), past('beer', 'Circle K', amount: 300000, hour: 22)];

      expect(predict('Circle K', history: history, amount: 32000), 'food');
      expect(
        CategoryPredictor.predict(title: 'Circle K', history: history, categories: all, at: DateTime(2026, 12, 23, 22), amount: 280000)?.id,
        'beer',
      );
    });

    test('a category no longer offered is skipped', () {
      expect(predict('Lan', history: <TransactionRecord>[past('gone', 'Lan')]), isNull);
    });

    test('it comes before the known words', () {
      expect(predict('grab', history: <TransactionRecord>[past('dating', 'Grab')]), 'dating');
    });
  });

  group('known words', () {
    const Map<String, String?> cases = <String, String?>{
      'Grab về nhà': 'transport',
      'grabfood trưa': 'delivery',
      'Highlands': 'coffee',
      'ca phe voi ban': 'coffee',
      'tiền điện tháng 12': 'electric',
      'nạp tiền điện thoại': 'phone',
      'đổ xăng': 'fuel',
      'do xang': 'fuel',
      'trà sữa': 'tea',
      'mua hoa quả': 'grocery',
      'cắt tóc': 'haircut',
      'cho mẹ': 'parents',
      'abc xyz': null,
      '': null,
    };

    for (final MapEntry<String, String?> entry in cases.entries) {
      test('"${entry.key}"', () => expect(predict(entry.key), entry.value));
    }

    test('a category of the user\'s own is found by its name', () {
      expect(predict('học đàn tháng 12', categories: <Category>[...all, category('mine', 'Học đàn')]), 'mine');
    });

    test('every id in the dictionary is a real category', () {
      final Set<String> ids = <String>{for (final DefaultCategory c in DefaultCategories.all) c.id};

      expect(VietnameseText.categoryWords.keys.where((String id) => !ids.contains(id)), isEmpty);
    });
  });
}
