import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/categories/data/default_categories.dart';
import '../../features/categories/data/tables/category_tables.dart';
import '../../features/transactions/data/default_wallets.dart';
import '../../features/transactions/data/tables/transaction_tables.dart';

part 'app_database.g.dart';

/// The on-device database. Tables live with their features; this only composes them.
@DriftDatabase(tables: <Type>[CategoryTemplates, MonthCategories, Months, LedgerTransactions, Wallets])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: fileName));

  AppDatabase.forTesting(super.executor);

  static const String fileName = 'penny';

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator migrator) async {
          await migrator.createAll();
          await seedDefaults();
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
