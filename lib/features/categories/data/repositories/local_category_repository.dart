import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/utils/id_utils.dart';
import '../../domain/entities/category.dart';
import '../../domain/enums/category_enums.dart';
import '../../domain/repositories/category_repository.dart';
import '../default_categories.dart';

/// Categories stored in the on-device database (local-only mode, and the offline copy later).
final class LocalCategoryRepository implements CategoryRepository {
  const LocalCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> ensureMonth(String monthKey) async {
    try {
      final bool created = await _db.transaction(() async {
        final MonthRow? existing = await (_db.select(_db.months)..where(($MonthsTable m) => m.monthKey.equals(monthKey))).getSingleOrNull();

        if (existing != null) return false;

        final List<CategoryTemplateRow> templates = await _db.select(_db.categoryTemplates).get();

        await _db.batch((Batch batch) {
          for (final CategoryTemplateRow template in templates) {
            batch.insert(_db.monthCategories, _monthRowFromTemplate(monthKey, template), mode: InsertMode.insertOrIgnore);
          }
          batch.insert(_db.months, MonthsCompanion.insert(monthKey: monthKey, initializedAt: DateTime.now()));
        });

        return true;
      });

      AppLogger.info(LogFlow.categories, 'month/ensure', 'categories of the month are ready', <String, Object?>{'month': monthKey, 'created': created});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'month/ensure', 'could not prepare the categories of the month', error, stackTrace, <String, Object?>{'month': monthKey});
      rethrow;
    }
  }

  @override
  Stream<List<Category>> watchMonth(String monthKey, CategoryKind kind, {bool includeHidden = false}) {
    final SimpleSelectStatement<$MonthCategoriesTable, MonthCategoryRow> query = _db.select(_db.monthCategories)
      ..where(
        ($MonthCategoriesTable c) =>
            c.monthKey.equals(monthKey) & c.kind.equals(kind.name) & (includeHidden ? const Constant<bool>(true) : c.hidden.equals(false)),
      )
      ..orderBy(<OrderClauseGenerator<$MonthCategoriesTable>>[($MonthCategoriesTable c) => OrderingTerm.asc(c.sortOrder)]);

    return query.watch().map((List<MonthCategoryRow> rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<String> add({
    required String monthKey,
    required String name,
    required String iconKey,
    required CategoryKind kind,
    required bool inDailyBudget,
    required CategoryScope scope,
    int? tone,
  }) async {
    final String id = IdUtils.newId();
    final Map<String, Object?> logData = <String, Object?>{'month': monthKey, 'kind': kind.name, 'scope': scope.name};

    try {
      await _db.transaction(() async {
        final int sortOrder = await _nextSortOrder(monthKey, kind);
        final CategoryTemplatesCompanion template = CategoryTemplatesCompanion.insert(
          id: id,
          name: name,
          iconKey: iconKey,
          kind: kind.name,
          role: CategoryRole.spending.name,
          sortOrder: sortOrder,
          inDailyBudget: inDailyBudget,
          tone: Value<int?>(tone),
        );
        final List<String> months = <String>[monthKey];

        if (scope == CategoryScope.thisMonthAndLater) {
          await _db.into(_db.categoryTemplates).insert(template);
          final List<MonthRow> later = await (_db.select(_db.months)..where(($MonthsTable m) => m.monthKey.isBiggerThanValue(monthKey))).get();
          months.addAll(later.map((MonthRow row) => row.monthKey));
        }
        for (final String month in months) {
          await _db.into(_db.monthCategories).insert(
                MonthCategoriesCompanion.insert(
                  monthKey: month,
                  id: id,
                  name: name,
                  iconKey: iconKey,
                  kind: kind.name,
                  role: CategoryRole.spending.name,
                  sortOrder: sortOrder,
                  inDailyBudget: inDailyBudget,
                  tone: Value<int?>(tone),
                ),
              );
        }
        logData['months'] = months.length;
      });
      AppLogger.info(LogFlow.categories, 'category/add', 'category added', logData);

      return id;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'category/add', 'could not add the category', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> update({required String monthKey, required String id, String? name, String? iconKey, int? tone, bool? hidden, bool? secondary}) async {
    final Map<String, Object?> logData = <String, Object?>{'month': monthKey, 'id': id, 'renamed': name != null, 'icon': iconKey, 'tone': tone, 'hidden': hidden, 'secondary': secondary};

    try {
      final int updated = await _db.transaction(() async {
        final int months = await (_db.update(_db.monthCategories)
              ..where(($MonthCategoriesTable c) => c.id.equals(id) & c.monthKey.isBiggerOrEqualValue(monthKey)))
            .write(
          MonthCategoriesCompanion(
            name: name == null ? const Value<String>.absent() : Value<String>(name),
            iconKey: iconKey == null ? const Value<String>.absent() : Value<String>(iconKey),
            tone: tone == null ? const Value<int?>.absent() : Value<int?>(tone),
            hidden: hidden == null ? const Value<bool>.absent() : Value<bool>(hidden),
            secondary: secondary == null ? const Value<bool>.absent() : Value<bool>(secondary),
          ),
        );

        // A "this month only" category has no template; the write then touches nothing.
        await (_db.update(_db.categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(id))).write(
          CategoryTemplatesCompanion(
            name: name == null ? const Value<String>.absent() : Value<String>(name),
            iconKey: iconKey == null ? const Value<String>.absent() : Value<String>(iconKey),
            tone: tone == null ? const Value<int?>.absent() : Value<int?>(tone),
            hidden: hidden == null ? const Value<bool>.absent() : Value<bool>(hidden),
            secondary: secondary == null ? const Value<bool>.absent() : Value<bool>(secondary),
          ),
        );

        return months;
      });

      AppLogger.info(LogFlow.categories, 'category/update', 'category updated', <String, Object?>{...logData, 'months': updated});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'category/update', 'could not update the category', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> reorder({required String monthKey, required List<String> orderedIds}) async {
    final Map<String, Object?> logData = <String, Object?>{'month': monthKey, 'count': orderedIds.length};

    try {
      await _db.transaction(() async {
        for (final (int index, String id) in orderedIds.indexed) {
          await (_db.update(_db.monthCategories)..where(($MonthCategoriesTable c) => c.id.equals(id) & c.monthKey.isBiggerOrEqualValue(monthKey)))
              .write(MonthCategoriesCompanion(sortOrder: Value<int>(index)));
          await (_db.update(_db.categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(id)))
              .write(CategoryTemplatesCompanion(sortOrder: Value<int>(index)));
        }
      });
      AppLogger.info(LogFlow.categories, 'category/reorder', 'categories reordered', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'category/reorder', 'could not reorder the categories', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> restoreDefaults(String monthKey) async {
    try {
      await _db.transaction(() async {
        await (_db.update(_db.monthCategories)..where(($MonthCategoriesTable c) => c.monthKey.isBiggerOrEqualValue(monthKey)))
            .write(const MonthCategoriesCompanion(hidden: Value<bool>(false)));
        await _db.update(_db.categoryTemplates).write(const CategoryTemplatesCompanion(hidden: Value<bool>(false)));
        for (final DefaultCategory category in DefaultCategories.all) {
          await (_db.update(_db.monthCategories)..where(($MonthCategoriesTable c) => c.id.equals(category.id) & c.monthKey.isBiggerOrEqualValue(monthKey)))
              .write(MonthCategoriesCompanion(name: Value<String>(category.name), iconKey: Value<String>(category.iconKey), tone: const Value<int?>(null), secondary: Value<bool>(category.secondary)));
          await (_db.update(_db.categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(category.id)))
              .write(CategoryTemplatesCompanion(name: Value<String>(category.name), iconKey: Value<String>(category.iconKey), tone: const Value<int?>(null), secondary: Value<bool>(category.secondary)));
        }
      });
      AppLogger.special(LogFlow.categories, 'defaults/restore', 'default categories restored', <String, Object?>{'month': monthKey});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'defaults/restore', 'could not restore the default categories', error, stackTrace, <String, Object?>{'month': monthKey});
      rethrow;
    }
  }

  Future<int> _nextSortOrder(String monthKey, CategoryKind kind) async {
    final Expression<int> maxOrder = _db.monthCategories.sortOrder.max();
    final TypedResult result = await (_db.selectOnly(_db.monthCategories)
          ..addColumns(<Expression<Object>>[maxOrder])
          ..where(_db.monthCategories.monthKey.equals(monthKey) & _db.monthCategories.kind.equals(kind.name)))
        .getSingle();

    return (result.read(maxOrder) ?? -1) + 1;
  }

  MonthCategoriesCompanion _monthRowFromTemplate(String monthKey, CategoryTemplateRow template) => MonthCategoriesCompanion.insert(
        monthKey: monthKey,
        id: template.id,
        name: template.name,
        iconKey: template.iconKey,
        kind: template.kind,
        role: template.role,
        sortOrder: template.sortOrder,
        inDailyBudget: template.inDailyBudget,
        hidden: Value<bool>(template.hidden),
        tone: Value<int?>(template.tone),
        secondary: Value<bool>(template.secondary),
      );

  Category _toDomain(MonthCategoryRow row) => Category(
        id: row.id,
        name: row.name,
        iconKey: row.iconKey,
        kind: CategoryKind.values.byName(row.kind),
        // An older backup or cloud copy may still name the removed card payment role: it reads as spending.
        role: CategoryRole.values.asNameMap()[row.role] ?? CategoryRole.spending,
        sortOrder: row.sortOrder,
        inDailyBudget: row.inDailyBudget,
        hidden: row.hidden,
        tone: row.tone,
        secondary: row.secondary,
      );
}
