import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';

/// The daily budget row, its excluded categories and the alerts already sent.
final class LocalBudgetRepository implements BudgetRepository {
  const LocalBudgetRepository(this._db);

  static const int settingsRowId = 1;

  final AppDatabase _db;

  @override
  Stream<BudgetSettings> watch() {
    final Stream<BudgetSettingsRow?> row =
        (_db.select(_db.budgetSettingsRows)..where(($BudgetSettingsRowsTable b) => b.id.equals(settingsRowId))).watchSingleOrNull();

    return row.asyncMap((BudgetSettingsRow? settings) async {
      final List<BudgetExcludedCategoryRow> excluded = await _db.select(_db.budgetExcludedCategories).get();

      return _toDomain(settings, excluded);
    });
  }

  @override
  Future<BudgetSettings> read() async {
    final BudgetSettingsRow? row = await (_db.select(_db.budgetSettingsRows)..where(($BudgetSettingsRowsTable b) => b.id.equals(settingsRowId))).getSingleOrNull();

    return _toDomain(row, await _db.select(_db.budgetExcludedCategories).get());
  }

  @override
  Future<void> save(BudgetSettings settings) async {
    final Map<String, Object?> logData = <String, Object?>{
      'daily': settings.dailyAmount,
      'excluded': settings.excludedCategoryIds.length,
      'notify': settings.notify,
      'at50': settings.alertAt50,
      'at80': settings.alertAt80,
      'over': settings.alertOver,
      'hide': settings.hideAmounts,
    };

    try {
      await _db.transaction(() async {
        await _db.into(_db.budgetSettingsRows).insertOnConflictUpdate(
              BudgetSettingsRowsCompanion.insert(
                id: const Value<int>(settingsRowId),
                dailyAmount: Value<int?>(settings.dailyAmount),
                notify: Value<bool>(settings.notify),
                alertAt50: Value<bool>(settings.alertAt50),
                alertAt80: Value<bool>(settings.alertAt80),
                alertOver: Value<bool>(settings.alertOver),
                hideAmounts: Value<bool>(settings.hideAmounts),
              ),
            );
        await _db.delete(_db.budgetExcludedCategories).go();
        for (final String id in settings.excludedCategoryIds) {
          await _db.into(_db.budgetExcludedCategories).insert(BudgetExcludedCategoriesCompanion.insert(categoryId: id));
        }
      });
      AppLogger.info(LogFlow.budget, 'settings/save', 'budget saved', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.budget, 'settings/save', 'could not save the budget', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<Set<int>> sentOn(String dayKey) async {
    final List<BudgetAlertRow> rows = await (_db.select(_db.budgetAlerts)..where(($BudgetAlertsTable a) => a.dayKey.equals(dayKey))).get();

    return rows.map((BudgetAlertRow row) => row.threshold).toSet();
  }

  @override
  Future<void> markSent(String dayKey, int threshold) async {
    await _db.into(_db.budgetAlerts).insert(BudgetAlertsCompanion.insert(dayKey: dayKey, threshold: threshold), mode: InsertMode.insertOrIgnore);
    AppLogger.special(LogFlow.budget, 'alert/send', 'budget warning sent', <String, Object?>{'day': dayKey, 'threshold': threshold});
  }

  BudgetSettings _toDomain(BudgetSettingsRow? row, List<BudgetExcludedCategoryRow> excluded) => BudgetSettings(
        dailyAmount: row?.dailyAmount,
        notify: row?.notify ?? true,
        alertAt50: row?.alertAt50 ?? true,
        alertAt80: row?.alertAt80 ?? true,
        alertOver: row?.alertOver ?? true,
        hideAmounts: row?.hideAmounts ?? true,
        excludedCategoryIds: excluded.map((BudgetExcludedCategoryRow e) => e.categoryId).toSet(),
      );
}
