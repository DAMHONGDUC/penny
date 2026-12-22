import 'package:drift/drift.dart';

/// The daily budget (PLAN.md §2.4); one row, id 1. No row means the budget was never set.
@DataClassName('BudgetSettingsRow')
class BudgetSettingsRows extends Table {
  IntColumn get id => integer()();
  IntColumn get dailyAmount => integer().nullable()();
  BoolColumn get notify => boolean().withDefault(const Constant(true))();
  BoolColumn get alertAt50 => boolean().withDefault(const Constant(true))();
  BoolColumn get alertAt80 => boolean().withDefault(const Constant(true))();
  BoolColumn get alertOver => boolean().withDefault(const Constant(true))();
  BoolColumn get hideAmounts => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Categories left out of the daily budget on top of those marked so (rent, bills).
@DataClassName('BudgetExcludedCategoryRow')
class BudgetExcludedCategories extends Table {
  TextColumn get categoryId => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{categoryId};
}

/// One row per alert sent, so each threshold fires at most once a day.
@DataClassName('BudgetAlertRow')
class BudgetAlerts extends Table {
  TextColumn get dayKey => text()();
  IntColumn get threshold => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{dayKey, threshold};
}
