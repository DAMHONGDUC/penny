import '../entities/category.dart';
import '../enums/category_enums.dart';

/// Categories per month. Cloud and local implementations share this contract.
abstract interface class CategoryRepository {
  /// Copies the templates into [monthKey] once; running it again changes nothing.
  Future<void> ensureMonth(String monthKey);

  /// Visible categories in order; [includeHidden] for the manage screen.
  Stream<List<Category>> watchMonth(String monthKey, CategoryKind kind, {bool includeHidden = false});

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

  /// Renames, re-icons or hides [id] in [monthKey], the later months and the templates.
  Future<void> update({required String monthKey, required String id, String? name, String? iconKey, bool? hidden});

  /// Puts [orderedIds] in that order from [monthKey] on.
  Future<void> reorder({required String monthKey, required List<String> orderedIds});

  /// Default categories get their names and icons back and every category shows again, from [monthKey] on.
  Future<void> restoreDefaults(String monthKey);
}
