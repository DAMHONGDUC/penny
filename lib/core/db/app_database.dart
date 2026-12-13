import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/budget/data/tables/budget_tables.dart';
import '../../features/categories/data/default_categories.dart';
import '../../features/categories/data/tables/category_tables.dart';
import '../../features/fixed_bills/data/tables/saved_qr_tables.dart';
import '../../features/qr/data/tables/merchant_tables.dart';
import '../../features/receipt/data/tables/receipt_tables.dart';
import '../../features/transactions/data/default_wallets.dart';
import '../../features/transactions/data/tables/transaction_tables.dart';

part 'app_database.g.dart';

/// The on-device database. Tables live with their features; this only composes them.
@DriftDatabase(
  tables: <Type>[
    CategoryTemplates,
    MonthCategories,
    Months,
    LedgerTransactions,
    Wallets,
    SavedQrs,
    BudgetSettingsRows,
    BudgetExcludedCategories,
    BudgetAlerts,
    MerchantCategories,
    Receipts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({String name = fileName}) : super(driftDatabase(name: name));

  AppDatabase.forTesting(super.executor);

  static const String fileName = 'penny';

  /// Sample data lives in its own file, so turning it on never touches the user's records.
  static const String demoFileName = 'penny_demo';

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator migrator) async {
          await migrator.createAll();
          await seedDefaults();
        },
        onUpgrade: (Migrator migrator, int from, int to) async {
          // v2: QR payments, fixed bills, daily budget, bill photos, hidden categories.
          if (from < 2) {
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.status);
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.savedQrId);
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.billPhotoPath);
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.billThumbPath);
            await migrator.addColumn(categoryTemplates, categoryTemplates.hidden);
            await migrator.addColumn(monthCategories, monthCategories.hidden);
            await migrator.createTable(savedQrs);
            await migrator.createTable(budgetSettingsRows);
            await migrator.createTable(budgetExcludedCategories);
            await migrator.createTable(budgetAlerts);
            await migrator.createTable(merchantCategories);
          }
          // v3: receipts already used to confirm a payment.
          if (from < 3) await migrator.createTable(receipts);
          // v4: a category colour picked apart from its icon, kept on transactions as a snapshot.
          if (from < 4) {
            await migrator.addColumn(categoryTemplates, categoryTemplates.tone);
            await migrator.addColumn(monthCategories, monthCategories.tone);
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.categoryTone);
          }
          // v5: a fixed bill holds any payment code. Bank and account are read from its payload; the payee's name moves to payee_name.
          // A database older than v2 just created saved_qrs in its v5 shape.
          if (from >= 2 && from < 5) {
            await migrator.alterTable(
              TableMigration(
                savedQrs,
                columnTransformer: <GeneratedColumn<Object>, Expression<Object>>{savedQrs.payeeName: const CustomExpression<String>('account_name')},
                // Added in v6; the rebuild makes the current shape, so it starts at its default here.
                newColumns: <GeneratedColumn<Object>>[savedQrs.remindOn],
              ),
            );
          }
          // v6: a master switch for the budget's notices and for each fixed bill's reminders, kept apart from the options under it.
          // From v2 to v4 the v5 rebuild above already gave saved_qrs its current shape, remind_on included.
          if (from >= 2 && from < 6) await migrator.addColumn(budgetSettingsRows, budgetSettingsRows.notify);
          if (from == 5) await migrator.addColumn(savedQrs, savedQrs.remindOn);
        },
      );

  /// Fixed ids, insert-or-ignore: safe to run on a database that already has them.
  Future<void> seedDefaults() async {
    await batch((Batch batch) {
      for (final (int index, DefaultCategory category) in DefaultCategories.all.indexed) {
        batch.insert(
          categoryTemplates,
          CategoryTemplatesCompanion.insert(
            id: category.id,
            name: category.name,
            iconKey: category.iconKey,
            kind: category.kind.name,
            role: category.role.name,
            sortOrder: index,
            inDailyBudget: category.inDailyBudget,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      for (final (int index, (String, String) wallet) in DefaultWallets.all.indexed) {
        batch.insert(
          wallets,
          WalletsCompanion.insert(id: wallet.$1, name: wallet.$2, sortOrder: index),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  /// Empties every table, then re-seeds; used by "delete all data" and before a restore.
  Future<void> wipe({bool reseed = true}) async {
    await transaction(() async {
      for (final TableInfo<Table, Object?> table in allTables) {
        await delete(table).go();
      }
      if (reseed) await seedDefaults();
    });
  }
}
