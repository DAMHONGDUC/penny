import '../enums/category_enums.dart';

/// A category as it exists in one month. The same [id] is reused in every month.
final class Category {
  const Category({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.kind,
    required this.role,
    required this.sortOrder,
    required this.inDailyBudget,
    this.hidden = false,
    this.tone,
  });

  final String id;
  final String name;

  /// Key into `AppIcons.category`; stored as text so icons can be redrawn without a migration.
  final String iconKey;
  final CategoryKind kind;
  final CategoryRole role;
  final int sortOrder;
  final bool inDailyBudget;

  /// Left out of pickers; past transactions keep their snapshot.
  final bool hidden;

  /// A `CategoryTones` index the user picked; null follows [iconKey].
  final int? tone;
}
