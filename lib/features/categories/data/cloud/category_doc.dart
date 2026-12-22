import '../../domain/entities/category.dart';
import '../../domain/enums/category_enums.dart';
import '../default_categories.dart';

/// `category_templates/{id}` and `months/{yyyy-MM}/categories/{id}` ⇄ [Category]; both share these fields.
final class CategoryDoc {
  static const String name = 'name';
  static const String iconKey = 'iconKey';
  static const String kind = 'type';
  static const String role = 'role';
  static const String sortOrder = 'sortOrder';
  static const String inDailyBudget = 'inDailyBudget';
  static const String hidden = 'hidden';
  static const String tone = 'tone';
  static const String secondary = 'secondary';

  /// On the month document: when its categories were copied from the templates.
  static const String initializedAt = 'initializedAt';

  static Map<String, Object?> write(Category category) => <String, Object?>{
        name: category.name,
        iconKey: category.iconKey,
        kind: category.kind.name,
        role: category.role.name,
        sortOrder: category.sortOrder,
        inDailyBudget: category.inDailyBudget,
        hidden: category.hidden,
        tone: category.tone,
        secondary: category.secondary,
      };

  static Category read(String id, Map<String, Object?> data) => Category(
        id: id,
        name: data[name] as String? ?? '',
        iconKey: data[iconKey] as String? ?? '',
        kind: CategoryKind.values.asNameMap()[data[kind]] ?? CategoryKind.expense,
        role: CategoryRole.values.asNameMap()[data[role]] ?? CategoryRole.spending,
        sortOrder: (data[sortOrder] as num?)?.toInt() ?? 0,
        inDailyBudget: data[inDailyBudget] as bool? ?? true,
        hidden: data[hidden] as bool? ?? false,
        tone: (data[tone] as num?)?.toInt(),
        secondary: readSecondary(id, data),
      );

  /// A document written before v26 has no section: the seeded one stands.
  static bool readSecondary(String id, Map<String, Object?> data) => data[secondary] as bool? ?? DefaultCategories.isSecondary(id);

  /// The seeded template for [category], placed at [index].
  static Map<String, Object?> fromDefault(DefaultCategory category, int index) => write(
        Category(
          id: category.id,
          name: category.name,
          iconKey: category.iconKey,
          kind: category.kind,
          role: category.role,
          sortOrder: index,
          inDailyBudget: category.inDailyBudget,
          secondary: category.secondary,
        ),
      );
}
