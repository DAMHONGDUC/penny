import '../entities/category.dart';
import '../enums/category_enums.dart';

/// Categories per month. Cloud and local implementations share this contract.
abstract interface class CategoryRepository {
  /// Copies the templates into [monthKey] once; running it again changes nothing.
  Future<void> ensureMonth(String monthKey);

  Stream<List<Category>> watchMonth(String monthKey, CategoryKind kind);

  /// Adds a category to [monthKey]; with [CategoryScope.thisMonthAndLater] also to the
  /// templates and every month already initialized after it. Returns the new id.
  Future<String> add({
    required String monthKey,
    required String name,
    required String iconKey,
    required CategoryKind kind,
    required bool inDailyBudget,
    required CategoryScope scope,
  });
}
