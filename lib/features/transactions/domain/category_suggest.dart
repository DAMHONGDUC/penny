import '../../categories/domain/entities/category.dart';
import 'entities/transaction_record.dart';

/// Category hints for a new transaction, read from the user's own past transactions.
abstract final class CategorySuggest {
  /// How far back the history is read.
  static const Duration lookBack = Duration(days: 90);

  /// The category of the latest past transaction with the same title, if it is still in [categories].
  static Category? forTitle(List<TransactionRecord> history, String title, List<Category> categories) {
    final String key = _key(title);

    if (key.isEmpty) return null;
    final List<TransactionRecord> sameTitle = history.where((TransactionRecord t) => _key(t.title) == key).toList()
      ..sort((TransactionRecord a, TransactionRecord b) => b.occurredAt.compareTo(a.occurredAt));

    for (final TransactionRecord past in sameTitle) {
      final Category? match = _match(past, categories);

      if (match != null) return match;
    }

    return null;
  }

  /// [categories] with the most used first; unused ones keep their own order after them.
  static List<Category> byUse(List<TransactionRecord> history, List<Category> categories) {
    final Map<String, int> uses = <String, int>{};

    for (final TransactionRecord past in history) {
      final Category? match = _match(past, categories);

      if (match != null) uses[match.id] = (uses[match.id] ?? 0) + 1;
    }
    final List<(int, Category)> indexed = categories.indexed.toList()
      ..sort(((int, Category) a, (int, Category) b) {
        final int byCount = (uses[b.$2.id] ?? 0).compareTo(uses[a.$2.id] ?? 0);

        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });

    return <Category>[for (final (int _, Category c) in indexed) c];
  }

  /// The ids in a picker's [count] tile slots. The first call takes the [ranked] order; after that every tile keeps
  /// its slot, a gone one is refilled in rank order, and a [selectedId] outside the slots takes the last one.
  static List<String> slots({required List<String>? previous, required List<Category> ranked, required String? selectedId, required int count}) {
    final Set<String> known = <String>{for (final Category c in ranked) c.id};
    final List<String> kept = <String>[for (final String id in previous ?? const <String>[]) if (known.contains(id)) id];

    for (final Category c in ranked) {
      if (kept.length >= count) break;
      if (!kept.contains(c.id)) kept.add(c.id);
    }
    if (selectedId != null && known.contains(selectedId) && !kept.contains(selectedId) && kept.isNotEmpty) kept[kept.length - 1] = selectedId;

    return kept;
  }

  /// A category keeps its id in every month, so a past one is found by id.
  static Category? _match(TransactionRecord past, List<Category> categories) => categories.where((Category c) => c.id == past.categoryId).firstOrNull;

  static String _key(String text) => text.trim().toLowerCase();
}
