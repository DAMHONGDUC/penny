import 'package:drift/drift.dart';

/// The master list copied into each new month.
@DataClassName('CategoryTemplateRow')
class CategoryTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  TextColumn get kind => text()();
  TextColumn get role => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get inDailyBudget => boolean()();

  /// Hidden from pickers; past transactions keep their snapshot (v2).
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  /// In the Secondary section rather than Main (v26).
  BoolColumn get secondary => boolean().withDefault(const Constant(false))();

  /// A `CategoryTones` index or an ARGB colour the user picked; null follows the icon (v4).
  IntColumn get tone => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// One row per category per month, keyed by (monthKey, id) — flat, no nesting.
@DataClassName('MonthCategoryRow')
class MonthCategories extends Table {
  TextColumn get monthKey => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  TextColumn get kind => text()();
  TextColumn get role => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get inDailyBudget => boolean()();

  /// Hidden from pickers; past transactions keep their snapshot (v2).
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  /// In the Secondary section rather than Main (v26).
  BoolColumn get secondary => boolean().withDefault(const Constant(false))();

  /// A `CategoryTones` index or an ARGB colour the user picked; null follows the icon (v4).
  IntColumn get tone => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{monthKey, id};
}

/// A month exists once its categories were copied; `ensureMonth` checks this row.
@DataClassName('MonthRow')
class Months extends Table {
  TextColumn get monthKey => text()();
  DateTimeColumn get initializedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{monthKey};
}
