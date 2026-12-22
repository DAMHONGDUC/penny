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
    int? tone,
  });

  /// Renames, re-icons, recolours, hides or moves [id] to the other section in [monthKey], the later months and the templates.
  /// A null argument leaves that field as it is.
  Future<void> update({required String monthKey, required String id, String? name, String? iconKey, int? tone, bool? hidden, bool? secondary});

  /// Puts [orderedIds] in that order from [monthKey] on.
  Future<void> reorder({required String monthKey, required List<String> orderedIds});

  /// Default categories get their names, icons, icon colours and sections back and every category shows again, from [monthKey] on.
  Future<void> restoreDefaults(String monthKey);
}
