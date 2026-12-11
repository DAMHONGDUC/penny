import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/domain/entities/transaction_record.dart';

/// One slice of the donut: a category's spending in the month.
final class CategorySpend {
  const CategorySpend({required this.categoryId, required this.name, required this.iconKey, required this.amount, required this.share, this.tone});

  final String categoryId;
  final String name;
  final String iconKey;

  /// The picked colour on the first transaction seen; null follows [iconKey].
  final int? tone;
  final int amount;

  /// 0–1 of the month's spending.
  final double share;
}

/// Spending by category, largest first. Savings and card payments are not spending (PLAN.md §2.2).
final class SpendingBreakdown {
  const SpendingBreakdown({required this.total, required this.slices});

  factory SpendingBreakdown.of(List<TransactionRecord> records) {
    final Map<String, TransactionRecord> firstSeen = <String, TransactionRecord>{};
    final Map<String, int> amounts = <String, int>{};

    for (final TransactionRecord record in records) {
      if (!isSpending(record)) continue;
      firstSeen.putIfAbsent(record.categoryId, () => record);
      amounts.update(record.categoryId, (int sum) => sum + record.amount, ifAbsent: () => record.amount);
    }
    final int total = amounts.values.fold(0, (int sum, int amount) => sum + amount);
    final List<CategorySpend> slices = <CategorySpend>[
      for (final MapEntry<String, int> entry in amounts.entries)
        CategorySpend(
          categoryId: entry.key,
          name: firstSeen[entry.key]!.categoryName,
          iconKey: firstSeen[entry.key]!.categoryIcon,
          tone: firstSeen[entry.key]!.categoryTone,
          amount: entry.value,
          share: total == 0 ? 0 : entry.value / total,
        ),
    ]..sort((CategorySpend a, CategorySpend b) => b.amount.compareTo(a.amount));

    return SpendingBreakdown(total: total, slices: slices);
  }

  final int total;
  final List<CategorySpend> slices;

  static bool isSpending(TransactionRecord record) => !record.isIncome && record.categoryRole == CategoryRole.spending;
}
