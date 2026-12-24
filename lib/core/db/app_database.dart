import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/budget/data/tables/budget_tables.dart';
import '../../features/categories/data/default_categories.dart';
import '../../features/categories/domain/enums/category_enums.dart';
import '../../features/categories/data/tables/category_tables.dart';
import '../../features/fixed_bills/data/default_fixed_bills.dart';
import '../../features/fixed_bills/data/tables/saved_qr_tables.dart';
import '../../features/fixed_bills/domain/saved_qr.dart' show AmountMode, BillRepeat;
import '../../features/notifications/data/tables/notification_tables.dart';
import '../../features/qr/data/tables/merchant_tables.dart';
import '../../features/quick_note/data/tables/note_message_tables.dart';
import '../../features/receipt/data/tables/receipt_tables.dart';
import '../../features/transactions/data/default_wallets.dart';
import '../../features/transactions/data/tables/transaction_tables.dart';
import '../../features/transactions/domain/entities/transaction_record.dart' show WalletKind;
import '../l10n/seed_l10n.dart';
import '../logging/app_logger.dart';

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
    InboxEntries,
    QuickNoteMessages,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({String name = fileName}) : super(driftDatabase(name: name));

  AppDatabase.forTesting(super.executor);

  static const String fileName = 'penny';

  /// Sample data lives in its own file, so turning it on never touches the user's records.
  static const String demoFileName = 'penny_demo';

  @override
  int get schemaVersion => 28;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator migrator) async {
          await migrator.createAll();
          await seedDefaults();
          await seedFixedBills(DateTime.now());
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
          // v26's columns, added this early because the steps below read whole category rows.
          if (from < 26) {
            await migrator.addColumn(categoryTemplates, categoryTemplates.secondary);
            await migrator.addColumn(monthCategories, monthCategories.secondary);
          }
          // v5: a fixed bill holds any payment code. Bank and account are read from its payload; the payee's name moves to payee_name.
          // A database older than v2 just created saved_qrs in its v5 shape.
          if (from >= 2 && from < 5) {
            await migrator.alterTable(
              TableMigration(
                savedQrs,
                columnTransformer: <GeneratedColumn<Object>, Expression<Object>>{savedQrs.payeeName: const CustomExpression<String>('account_name')},
                // Added in v6; the rebuild makes the current shape, so it starts at its default here.
                newColumns: <GeneratedColumn<Object>>[savedQrs.remindOn, savedQrs.kind, savedQrs.description, savedQrs.sortOrder],
              ),
            );
          }
          // v6: a master switch for the budget's notices and for each fixed bill's reminders, kept apart from the options under it.
          // From v2 to v4 the v5 rebuild above already gave saved_qrs its current shape, remind_on included.
          if (from >= 2 && from < 6) await migrator.addColumn(budgetSettingsRows, budgetSettingsRows.notify);
          if (from == 5) await migrator.addColumn(savedQrs, savedQrs.remindOn);
          // v7: no new columns. Travel takes Health's place in the grid and Health moves behind "Other"; Investing joins the savings categories.
          if (from < 7) {
            await travelReplacesHealth(DateTime.now());
            await addInvest(DateTime.now());
          }
          // v8: sources the user adds and a credit card kind with its debt; the card a card payment went to, which v20
          // takes away again, is not added.
          if (from < 8) {
            await migrator.addColumn(wallets, wallets.kind);
            await migrator.addColumn(wallets, wallets.creditOwed);
            await migrator.addColumn(wallets, wallets.creditOwedAt);
          }
          // v9: no new columns; the v14 step adds the seeded credit lines, which need v14's hidden column.
          // v10: a fixed bill is income or expense (added by the v5 rebuild, or with saved_qrs before v2).
          if (from >= 5 && from < 10) await migrator.addColumn(savedQrs, savedQrs.kind);
          // v10: Sports joins the expense categories and Freelancer the income ones, each before its Other.
          if (from < 10) {
            await addDefaultCategory(DefaultCategories.sportId, DateTime.now());
            await addDefaultCategory(DefaultCategories.freelanceId, DateTime.now());
          }
          // v11: a transaction has a title of its own; the old note stays as its description.
          if (from < 11) await migrator.addColumn(ledgerTransactions, ledgerTransactions.title);
          // v12: the Notifications screen keeps every notice the app raised.
          if (from < 12) await migrator.createTable(inboxEntries);
          // v13: a fixed bill has an optional description. Before v5 the rebuild above added it; before v2 saved_qrs was created with it.
          if (from >= 5 && from < 13) await migrator.addColumn(savedQrs, savedQrs.description);
          // v14: a source can be hidden from the pickers. Every bank joins the seeded sources with its credit line,
          // shown, after the ones already there.
          if (from < 14) {
            await migrator.addColumn(wallets, wallets.hidden);
            await addDefaultWallets(DateTime.now());
          }
          // v15: no new columns. Penny ships fewer sources; a dropped one goes unless a transaction or fixed bill uses it.
          if (from < 15) await dropRetiredWallets(cardColumn: from >= 8);
          // v16 (card limit), v17 (card payment fee) and v18 (account balance) are taken away again by v19 and v20.
          // v19: the card limit and account balance columns go.
          if (from >= 16 && from < 19) await migrator.alterTable(TableMigration(wallets));
          // v20: Penny has no card payments any more.
          if (from < 20) {
            await dropCardPayments();
            // The card and fee columns came with v8 and v17. The rebuild makes the current shape, so v21's platform_id and v27's place start empty.
            if (from >= 8) {
              await migrator.alterTable(
                TableMigration(
                  ledgerTransactions,
                  newColumns: <GeneratedColumn<Object>>[
                    ledgerTransactions.platformId,
                    ledgerTransactions.placeName,
                    ledgerTransactions.latitude,
                    ledgerTransactions.longitude,
                  ],
                ),
              );
            }
          }
          // v21: a transaction names the app it was bought on; AI and four everyday categories join the expense ones.
          // From v8 to v19 the v20 rebuild above already gave ledger_transactions its current shape, platform_id included.
          if (from < 8 || from == 20) await migrator.addColumn(ledgerTransactions, ledgerTransactions.platformId);
          if (from < 21) {
            for (final String id in DefaultCategories.addedV21) {
              await addDefaultCategory(id, DateTime.now());
            }
          }
          // v22: fixed items keep the order the user drags them into. Before v5 saved_qrs was created or rebuilt with it.
          if (from >= 5 && from < 22) await migrator.addColumn(savedQrs, savedQrs.sortOrder);
          // v23: the catch-all is named "Unknown"; a name the user typed is kept.
          if (from >= 2 && from < 23) await renameCatchAll();
          // v24: the daily budget also warns at half.
          if (from >= 2 && from < 24) await migrator.addColumn(budgetSettingsRows, budgetSettingsRows.alertAt50);
          // v25: no new columns. Many more categories of both kinds join, each before its kind's catch-all.
          if (from < 25) {
            for (final String id in DefaultCategories.addedV25) {
              await addDefaultCategory(id, DateTime.now(), skipSameName: true);
            }
          }
          // v26: two sections. The wide v25 set moves to Secondary; everything else stays in Main.
          if (from < 26) await moveToSecondary(DefaultCategories.addedV25);
          // v27: where a transaction was made. As with v21, the v20 rebuild already gave v8 to v19 these columns.
          if (from < 8 || (from >= 20 && from < 27)) {
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.placeName);
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.latitude);
            await migrator.addColumn(ledgerTransactions, ledgerTransactions.longitude);
          }
          // v28: the quick note chat is kept.
          if (from < 28) await migrator.createTable(quickNoteMessages);
        },
      );

  /// Takes card payments out: what earlier versions put on a card for one goes, each payment stays as an expense in
  /// Other (it already lowered what was left), and the category leaves every list.
  Future<void> dropCardPayments() async {
    await customStatement("DELETE FROM ledger_transactions WHERE kind = 'income' AND category_role = 'cardPayment'");
    await customStatement('''
UPDATE ledger_transactions SET
  category_id = 'other',
  category_name = COALESCE((SELECT name FROM category_templates WHERE id = 'other'), category_name),
  category_icon = COALESCE((SELECT icon_key FROM category_templates WHERE id = 'other'), category_icon),
  category_tone = NULL,
  category_role = 'spending'
WHERE category_role = 'cardPayment' ''');
    await customStatement("UPDATE saved_qrs SET category_id = 'other' WHERE category_id = 'card_payment'");
    await customStatement("DELETE FROM month_categories WHERE id = 'card_payment' OR role = 'cardPayment'");
    await customStatement("DELETE FROM category_templates WHERE id = 'card_payment' OR role = 'cardPayment'");
    await customStatement("DELETE FROM budget_excluded_categories WHERE category_id = 'card_payment'");
  }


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
            secondary: Value<bool>(category.secondary),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      for (final (int index, DefaultWallet wallet) in DefaultWallets.all.indexed) {
        batch.insert(wallets, _seededWallet(wallet, index, DateTime.now()), mode: InsertMode.insertOrIgnore);
      }
    });
  }

  /// The starter fixed items, insert-or-ignore. Only a new install and "delete all data" get them.
  Future<void> seedFixedBills(DateTime now) async {
    await batch((Batch batch) {
      for (final DefaultFixedBill bill in DefaultFixedBills.all) {
        batch.insert(
          savedQrs,
          SavedQrsCompanion.insert(
            id: bill.id,
            kind: Value<String>(bill.kind.name),
            name: bill.name,
            iconKey: bill.iconKey,
            payload: '',
            amountMode: AmountMode.ask.name,
            categoryId: bill.categoryId,
            walletId: DefaultWallets.cashId,
            repeat: BillRepeat.monthly.name,
            dueDay: Value<int?>(bill.dueDay),
            lastPaidPeriod: Value<String?>(bill.paidThrough(now)),
            createdAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  /// Adds each seeded source this database lacks after the sources it has, in [DefaultWallets.all]'s order.
  /// Safe to run twice.
  Future<void> addDefaultWallets(DateTime now) async {
    await transaction(() async {
      final Set<String> have = (await select(wallets).get()).map((WalletRow w) => w.id).toSet();
      final QueryRow last = await customSelect('SELECT MAX(sort_order) AS last FROM wallets').getSingle();
      int next = (last.read<int?>('last') ?? -1) + 1;

      for (final DefaultWallet wallet in DefaultWallets.all) {
        if (have.contains(wallet.id)) continue;
        await into(wallets).insert(_seededWallet(wallet, next++, now), mode: InsertMode.insertOrIgnore);
      }
    });
  }

  /// Deletes each source [DefaultWallets.retired] names that nothing points at. One still in use stays as the user's own.
  /// [cardColumn]: the transactions still carry the card a card payment went to (v8 to v19), which also keeps one.
  Future<void> dropRetiredWallets({required bool cardColumn}) async {
    final List<String> ids = DefaultWallets.retired.toList();
    final String marks = List<String>.filled(ids.length, '?').join(', ');

    await customStatement(
      'DELETE FROM wallets WHERE id IN ($marks) '
      'AND id NOT IN (SELECT wallet_id FROM ledger_transactions WHERE wallet_id IS NOT NULL) '
      '${cardColumn ? 'AND id NOT IN (SELECT to_wallet_id FROM ledger_transactions WHERE to_wallet_id IS NOT NULL) ' : ''}'
      'AND id NOT IN (SELECT wallet_id FROM saved_qrs WHERE wallet_id IS NOT NULL)',
      ids,
    );
  }

  /// A seeded credit line starts owing nothing, from [now].
  WalletsCompanion _seededWallet(DefaultWallet wallet, int sortOrder, DateTime now) {
    final bool credit = wallet.kind == WalletKind.credit;

    return WalletsCompanion.insert(
      id: wallet.id,
      name: wallet.name,
      sortOrder: sortOrder,
      kind: Value<String>(wallet.kind.name),
      creditOwed: Value<int?>(credit ? 0 : null),
      creditOwedAt: Value<DateTime?>(credit ? now : null),
    );
  }

  /// Puts Travel in Health's slot and moves Health after the other expense categories, from [now]'s month on.
  /// A travel category the user made is moved up, else the default is added. Safe to run twice.
  Future<void> travelReplacesHealth(DateTime now) async {
    final String fromMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final DefaultCategory travel = DefaultCategories.all.firstWhere((DefaultCategory c) => c.id == DefaultCategories.travelId);

    await transaction(() async {
      final CategoryTemplateRow? own = await (select(categoryTemplates)
            ..where(($CategoryTemplatesTable c) => (c.id.equals(travel.id) | c.iconKey.equals(travel.iconKey)) & c.kind.equals(travel.kind.name))
            ..orderBy(<OrderClauseGenerator<$CategoryTemplatesTable>>[($CategoryTemplatesTable c) => OrderingTerm(expression: c.sortOrder)])
            ..limit(1))
          .getSingleOrNull();
      final String travelId = own?.id ?? travel.id;
      final CategoryTemplateRow? health = await (select(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(DefaultCategories.healthId))).getSingleOrNull();

      // Already done: Travel sits before Health.
      if (own != null && health != null && own.sortOrder < health.sortOrder) return;
      final int last = await _lastSortOrder('category_templates', travel.kind.name);
      final int slot = health?.sortOrder ?? last + 1;

      if (own == null) {
        await into(categoryTemplates).insert(
          CategoryTemplatesCompanion.insert(
            id: travel.id,
            name: travel.name,
            iconKey: travel.iconKey,
            kind: travel.kind.name,
            role: travel.role.name,
            sortOrder: slot,
            inDailyBudget: travel.inDailyBudget,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      } else {
        await (update(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(travelId))).write(CategoryTemplatesCompanion(sortOrder: Value<int>(slot)));
      }
      if (health != null) {
        await (update(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(health.id))).write(CategoryTemplatesCompanion(sortOrder: Value<int>(last + 1)));
      }
      // The catch-all stays the last expense category.
      await (update(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(DefaultCategories.otherId))).write(CategoryTemplatesCompanion(sortOrder: Value<int>(last + 2)));

      final List<MonthRow> months = await (select(this.months)..where(($MonthsTable m) => m.monthKey.isBiggerOrEqualValue(fromMonth))).get();

      for (final MonthRow month in months) {
        Future<MonthCategoryRow?> row(String id) =>
            (select(monthCategories)..where(($MonthCategoriesTable c) => c.monthKey.equals(month.monthKey) & c.id.equals(id))).getSingleOrNull();
        final MonthCategoryRow? monthHealth = await row(DefaultCategories.healthId);
        final MonthCategoryRow? monthTravel = await row(travelId);
        final int monthLast = await _lastSortOrder('month_categories', travel.kind.name, monthKey: month.monthKey);
        final int monthSlot = monthHealth?.sortOrder ?? monthLast + 1;

        if (monthTravel == null) {
          await into(monthCategories).insert(
            MonthCategoriesCompanion.insert(
              monthKey: month.monthKey,
              id: travelId,
              name: own?.name ?? travel.name,
              iconKey: travel.iconKey,
              kind: travel.kind.name,
              role: own?.role ?? travel.role.name,
              sortOrder: monthSlot,
              inDailyBudget: own?.inDailyBudget ?? travel.inDailyBudget,
            ),
            mode: InsertMode.insertOrIgnore,
          );
        } else {
          await (update(monthCategories)..where(($MonthCategoriesTable c) => c.monthKey.equals(month.monthKey) & c.id.equals(travelId)))
              .write(MonthCategoriesCompanion(sortOrder: Value<int>(monthSlot)));
        }
        if (monthHealth != null) {
          await (update(monthCategories)..where(($MonthCategoriesTable c) => c.monthKey.equals(month.monthKey) & c.id.equals(monthHealth.id)))
              .write(MonthCategoriesCompanion(sortOrder: Value<int>(monthLast + 1)));
        }
        await (update(monthCategories)..where(($MonthCategoriesTable c) => c.monthKey.equals(month.monthKey) & c.id.equals(DefaultCategories.otherId)))
            .write(MonthCategoriesCompanion(sortOrder: Value<int>(monthLast + 2)));
      }
    });
  }

  /// Adds Investing (a savings category, for the savings goal) just before the catch-all. Safe to run twice.
  Future<void> addInvest(DateTime now) => addDefaultCategory(DefaultCategories.investId, now);

  /// Gives both catch-all categories their current seeded name, unless the user renamed them.
  Future<void> renameCatchAll() async {
    final List<String> oldNames = <String>[SeedL10n.text.seedCategoryOtherOld];

    for (final DefaultCategory seed in DefaultCategories.all.where((DefaultCategory c) => DefaultCategories.catchAllIds.contains(c.id))) {
      final int templates = await (update(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(seed.id) & c.name.isIn(oldNames)))
          .write(CategoryTemplatesCompanion(name: Value<String>(seed.name)));
      final int months = await (update(monthCategories)..where(($MonthCategoriesTable c) => c.id.equals(seed.id) & c.name.isIn(oldNames)))
          .write(MonthCategoriesCompanion(name: Value<String>(seed.name)));

      AppLogger.info(LogFlow.categories, 'defaults/renameCatchAll', 'catch-all category renamed', <String, Object?>{'id': seed.id, 'templates': templates, 'months': months});
    }
  }

  /// Puts the categories named by [ids] in the Secondary section, in the templates and every month.
  Future<void> moveToSecondary(List<String> ids) async {
    final int templates = await (update(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.isIn(ids)))
        .write(const CategoryTemplatesCompanion(secondary: Value<bool>(true)));
    final int months = await (update(monthCategories)..where(($MonthCategoriesTable c) => c.id.isIn(ids)))
        .write(const MonthCategoriesCompanion(secondary: Value<bool>(true)));

    AppLogger.info(LogFlow.categories, 'defaults/moveToSecondary', 'default categories moved to the secondary group', <String, Object?>{'templates': templates, 'months': months});
  }

  /// Adds the seeded category [id] just before its kind's catch-all ("Other"), in [now]'s month onwards; earlier months keep
  /// theirs. Safe to run twice. [skipSameName] leaves it out when the user already made one of that name.
  Future<void> addDefaultCategory(String id, DateTime now, {bool skipSameName = false}) async {
    final String fromMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final DefaultCategory added = DefaultCategories.all.firstWhere((DefaultCategory c) => c.id == id);
    final String otherId = added.kind == CategoryKind.income ? DefaultCategories.otherIncomeId : DefaultCategories.otherId;

    await transaction(() async {
      if (await (select(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(added.id))).getSingleOrNull() != null) return;
      if (skipSameName) {
        final List<CategoryTemplateRow> sameKind = await (select(categoryTemplates)..where(($CategoryTemplatesTable c) => c.kind.equals(added.kind.name))).get();

        if (sameKind.any((CategoryTemplateRow c) => c.name.trim().toLowerCase() == added.name.toLowerCase())) return;
      }
      final int last = await _lastSortOrder('category_templates', added.kind.name);

      await into(categoryTemplates).insert(
        CategoryTemplatesCompanion.insert(
          id: added.id,
          name: added.name,
          iconKey: added.iconKey,
          kind: added.kind.name,
          role: added.role.name,
          sortOrder: last + 1,
          inDailyBudget: added.inDailyBudget,
            secondary: Value<bool>(added.secondary),
        ),
        mode: InsertMode.insertOrIgnore,
      );
      await (update(categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals(otherId))).write(CategoryTemplatesCompanion(sortOrder: Value<int>(last + 2)));

      final List<MonthRow> months = await (select(this.months)..where(($MonthsTable m) => m.monthKey.isBiggerOrEqualValue(fromMonth))).get();

      for (final MonthRow month in months) {
        final int monthLast = await _lastSortOrder('month_categories', added.kind.name, monthKey: month.monthKey);

        await into(monthCategories).insert(
          MonthCategoriesCompanion.insert(
            monthKey: month.monthKey,
            id: added.id,
            name: added.name,
            iconKey: added.iconKey,
            kind: added.kind.name,
            role: added.role.name,
            sortOrder: monthLast + 1,
            inDailyBudget: added.inDailyBudget,
            secondary: Value<bool>(added.secondary),
          ),
          mode: InsertMode.insertOrIgnore,
        );
        await (update(monthCategories)..where(($MonthCategoriesTable c) => c.monthKey.equals(month.monthKey) & c.id.equals(otherId)))
            .write(MonthCategoriesCompanion(sortOrder: Value<int>(monthLast + 2)));
      }
    });
  }

  Future<int> _lastSortOrder(String table, String kind, {String? monthKey}) async {
    final QueryRow row = await customSelect(
      'SELECT MAX(sort_order) AS last FROM $table WHERE kind = ?${monthKey == null ? '' : ' AND month_key = ?'}',
      variables: <Variable<Object>>[Variable<String>(kind), if (monthKey != null) Variable<String>(monthKey)],
    ).getSingle();

    return row.read<int?>('last') ?? -1;
  }

  /// Empties every table, then re-seeds; used by "delete all data" and before a restore.
  /// [fixedBills]: "delete all data" starts over like a new install, with the starter fixed items.
  Future<void> wipe({bool reseed = true, bool fixedBills = false}) async {
    await transaction(() async {
      for (final TableInfo<Table, Object?> table in allTables) {
        await delete(table).go();
      }
      if (reseed) await seedDefaults();
      if (reseed && fixedBills) await seedFixedBills(DateTime.now());
    });
  }
}
