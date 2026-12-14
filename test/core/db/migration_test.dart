import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';

import 'generated/schema.dart';
import 'package:drift/drift.dart' show OrderClauseGenerator, OrderingTerm, Value;
import 'package:penny/features/qr/domain/payment_qr.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;
import 'generated/schema_v9.dart' as v9;
import 'generated/schema_v13.dart' as v13;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // The app always migrates to its current version, so every older schema is checked against it.
  for (final int from in <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]) {
    test('v$from upgrades to exactly the current schema', () async {
      final InitializedSchema schema = await verifier.schemaAt(from);
      final AppDatabase db = AppDatabase.forTesting(schema.newConnection());

      await verifier.migrateAndValidate(db, db.schemaVersion);
      await db.close();
    });
  }

  test('a v1 transaction survives the upgrade as paid with no photo', () async {
    final InitializedSchema schema = await verifier.schemaAt(1);
    final v1.DatabaseAtV1 old = v1.DatabaseAtV1(schema.newConnection());
    final DateTime when = DateTime(2026, 12, 9, 12);
    // The v1 snapshot stores dates as unix seconds, as drift does by default.
    final int seconds = when.millisecondsSinceEpoch ~/ 1000;

    await old.into(old.ledgerTransactions).insert(
          v1.LedgerTransactionsCompanion.insert(
            id: 't1',
            monthKey: '2026-12',
            kind: 'expense',
            amount: 85000,
            categoryId: 'food',
            categoryName: 'Ăn uống',
            categoryIcon: 'food',
            categoryRole: 'spending',
            walletId: 'cash',
            occurredAt: seconds,
            createdAt: seconds,
            updatedAt: seconds,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final TransactionRow row = await (db.select(db.ledgerTransactions)..where(($LedgerTransactionsTable t) => t.id.equals('t1'))).getSingle();

    expect(row.amount, 85000);
    expect(row.status, 'paid');
    expect(row.billPhotoPath, isNull);
    expect(row.categoryTone, isNull);
    expect(await db.select(db.savedQrs).get(), isEmpty);
    await db.close();
  });

  test('a v4 fixed bill keeps its code and payee name in v5', () async {
    final InitializedSchema schema = await verifier.schemaAt(4);
    final v4.DatabaseAtV4 old = v4.DatabaseAtV4(schema.newConnection());
    const String payload = '00020101021138540010A00000072701240006970415011011223344550208QRIBFTTA53037045802VN5910EVN HA NOI6304BED5';

    await old.into(old.savedQrs).insert(
          v4.SavedQrsCompanion.insert(
            id: 'b1',
            name: 'Tiền điện',
            iconKey: 'bills',
            payload: payload,
            bankBin: '970415',
            accountNumber: '1122334455',
            accountName: const Value<String>('EVN HA NOI'),
            amountMode: 'last',
            categoryId: 'bills',
            walletId: 'vietinbank',
            repeat: 'monthly',
            createdAt: DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final SavedQrRow row = await (db.select(db.savedQrs)..where(($SavedQrsTable q) => q.id.equals('b1'))).getSingle();

    expect(row.payeeName, 'EVN HA NOI');
    expect(row.payload, payload);
    // Bank and account now come from the code itself.
    expect(PaymentQrReader.read(row.payload).accountNumber, '1122334455');
    await db.close();
  });

  test('a v5 fixed bill and budget keep their options, with the new master switches on', () async {
    final InitializedSchema schema = await verifier.schemaAt(5);
    final v5.DatabaseAtV5 old = v5.DatabaseAtV5(schema.newConnection());

    await old.into(old.savedQrs).insert(
          v5.SavedQrsCompanion.insert(
            id: 'b1',
            name: 'Tiền điện',
            iconKey: 'bills',
            payload: 'code',
            amountMode: 'last',
            categoryId: 'bills',
            walletId: 'vietinbank',
            repeat: 'monthly',
            remindOverdue: const Value<int>(0),
            createdAt: DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000,
          ),
        );
    await old.into(old.budgetSettingsRows).insert(v5.BudgetSettingsRowsCompanion.insert(id: const Value<int>(1), dailyAmount: const Value<int?>(300000), alertAt80: const Value<int>(0)));
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final SavedQrRow bill = await (db.select(db.savedQrs)..where(($SavedQrsTable q) => q.id.equals('b1'))).getSingle();
    final BudgetSettingsRow budget = await db.select(db.budgetSettingsRows).getSingle();

    expect(bill.remindOn, isTrue);
    expect(bill.remindOverdue, isFalse);
    expect(budget.notify, isTrue);
    expect(budget.alertAt80, isFalse);
    await db.close();
  });

  test('v6 to v7: Travel takes Health\'s grid slot from this month on, Health moves last', () async {
    final InitializedSchema schema = await verifier.schemaAt(6);
    final v6.DatabaseAtV6 old = v6.DatabaseAtV6(schema.newConnection());
    final DateTime now = DateTime.now();
    final String thisMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    const String pastMonth = '2020-01';
    const List<String> ids = <String>['food', 'health', 'gifts', 'other'];

    for (final (int i, String id) in ids.indexed) {
      await old.into(old.categoryTemplates).insert(
            v6.CategoryTemplatesCompanion.insert(id: id, name: id, iconKey: id, kind: 'expense', role: 'spending', sortOrder: i, inDailyBudget: 1),
          );
      for (final String month in <String>[pastMonth, thisMonth]) {
        await old.into(old.monthCategories).insert(
              v6.MonthCategoriesCompanion.insert(monthKey: month, id: id, name: id, iconKey: id, kind: 'expense', role: 'spending', sortOrder: i, inDailyBudget: 1),
            );
      }
    }
    for (final String month in <String>[pastMonth, thisMonth]) {
      await old.into(old.months).insert(v6.MonthsCompanion.insert(monthKey: month, initializedAt: 0));
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    Future<List<String>> order(String month) async {
      final List<MonthCategoryRow> rows = await (db.select(db.monthCategories)
            ..where(($MonthCategoriesTable c) => c.monthKey.equals(month))
            ..where(($MonthCategoriesTable c) => c.kind.equals('expense'))
            ..orderBy(<OrderClauseGenerator<$MonthCategoriesTable>>[($MonthCategoriesTable c) => OrderingTerm(expression: c.sortOrder)]))
          .get();

      return rows.map((MonthCategoryRow r) => r.id).toList();
    }

    expect(await order(thisMonth), <String>['food', 'travel', 'gifts', 'health', 'invest', 'sport', 'other']);
    expect(await order(pastMonth), <String>['food', 'health', 'gifts', 'other']);
    final List<CategoryTemplateRow> templates = await (db.select(db.categoryTemplates)
          ..where(($CategoryTemplatesTable c) => c.kind.equals('expense'))
          ..orderBy(<OrderClauseGenerator<$CategoryTemplatesTable>>[($CategoryTemplatesTable c) => OrderingTerm(expression: c.sortOrder)]))
        .get();
    expect(templates.map((CategoryTemplateRow r) => r.id), <String>['food', 'travel', 'gifts', 'health', 'invest', 'sport', 'other']);
    await db.close();
  });

  test('v6 to v7: a travel category the user made is the one moved up, no second one', () async {
    final InitializedSchema schema = await verifier.schemaAt(6);
    final v6.DatabaseAtV6 old = v6.DatabaseAtV6(schema.newConnection());

    for (final (int i, (String, String) c) in <(String, String)>[('food', 'food'), ('health', 'health'), ('my-trip', 'travel')].indexed) {
      await old.into(old.categoryTemplates).insert(
            v6.CategoryTemplatesCompanion.insert(id: c.$1, name: c.$1, iconKey: c.$2, kind: 'expense', role: 'spending', sortOrder: i, inDailyBudget: 1),
          );
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<CategoryTemplateRow> templates = await (db.select(db.categoryTemplates)
          ..where(($CategoryTemplatesTable c) => c.kind.equals('expense'))
          ..orderBy(<OrderClauseGenerator<$CategoryTemplatesTable>>[($CategoryTemplatesTable c) => OrderingTerm(expression: c.sortOrder)]))
        .get();

    expect(templates.map((CategoryTemplateRow r) => r.id), <String>['food', 'my-trip', 'health', 'invest', 'sport']);
    await db.close();
  });

  test('v7 to v8: an existing source stays an ordinary one with no debt', () async {
    final InitializedSchema schema = await verifier.schemaAt(7);
    final v7.DatabaseAtV7 old = v7.DatabaseAtV7(schema.newConnection());

    await old.into(old.wallets).insert(v7.WalletsCompanion.insert(id: 'cash', name: 'Tiền mặt', sortOrder: 0));
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final WalletRow cash = await (db.select(db.wallets)..where(($WalletsTable w) => w.id.equals('cash'))).getSingle();

    expect(cash.kind, 'standard');
    expect(cash.creditOwed, isNull);
    await db.close();
  });

  test('v8 to v9: the new accounts and the credit lines join after the sources already there, the credit lines owing nothing', () async {
    final InitializedSchema schema = await verifier.schemaAt(8);
    final v8.DatabaseAtV8 old = v8.DatabaseAtV8(schema.newConnection());

    for (final (int index, String id) in <String>['cash', 'vcb', 'vietinbank', 'momo', 'mine'].indexed) {
      await old.into(old.wallets).insert(v8.WalletsCompanion.insert(id: id, name: id, sortOrder: index));
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<WalletRow> rows = await (db.select(db.wallets)..orderBy(<OrderClauseGenerator<$WalletsTable>>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)])).get();

    expect(rows.take(12).map((WalletRow w) => w.id), <String>['cash', 'vcb', 'vietinbank', 'momo', 'mine', 'bidv', 'tcb', 'vcb_credit', 'vietinbank_credit', 'bidv_credit', 'tcb_credit', 'momo_later']);
    expect(rows.take(12).skip(7).map((WalletRow w) => (w.kind, w.creditOwed)), everyElement(('credit', 0)));
    expect(rows.take(12).map((WalletRow w) => w.hidden), everyElement(isFalse));
    await db.close();
  });

  test('v9 to v10: a fixed bill becomes a fixed expense, and Thể thao and Freelancer join the categories', () async {
    final InitializedSchema schema = await verifier.schemaAt(9);
    final v9.DatabaseAtV9 old = v9.DatabaseAtV9(schema.newConnection());

    await old.into(old.savedQrs).insert(
          v9.SavedQrsCompanion.insert(
            id: 'b1',
            name: 'Tiền điện',
            iconKey: 'bills',
            payload: 'code',
            amountMode: 'last',
            categoryId: 'bills',
            walletId: 'vietinbank',
            repeat: 'monthly',
            createdAt: DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final SavedQrRow bill = await (db.select(db.savedQrs)..where(($SavedQrsTable q) => q.id.equals('b1'))).getSingle();

    expect(bill.kind, 'expense');
    expect(bill.name, 'Tiền điện');
    expect(await (db.select(db.categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals('sport'))).getSingleOrNull(), isNotNull);
    expect(await (db.select(db.categoryTemplates)..where(($CategoryTemplatesTable c) => c.id.equals('freelance'))).getSingleOrNull(), isNotNull);
    await db.close();
  });

  test('v13 to v14: every other bank joins with its credit line, shown, after the sources already there', () async {
    final InitializedSchema schema = await verifier.schemaAt(13);
    final v13.DatabaseAtV13 old = v13.DatabaseAtV13(schema.newConnection());

    for (final (int index, String id) in <String>['cash', 'vcb', 'mine'].indexed) {
      await old.into(old.wallets).insert(v13.WalletsCompanion.insert(id: id, name: id, sortOrder: index));
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<WalletRow> rows = await (db.select(db.wallets)..orderBy(<OrderClauseGenerator<$WalletsTable>>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)])).get();
    final Map<String, WalletRow> byId = <String, WalletRow>{for (final WalletRow w in rows) w.id: w};

    expect(rows.take(3).map((WalletRow w) => (w.id, w.hidden)), <(String, bool)>[('cash', false), ('vcb', false), ('mine', false)]);
    expect(rows.skip(3).first.sortOrder, greaterThan(rows[2].sortOrder));
    expect(rows.map((WalletRow w) => w.hidden), everyElement(isFalse));
    expect(byId['mbbank'], isNotNull);
    expect(byId['mbbank_credit']?.kind, 'credit');
    expect(byId['mbbank_credit']?.creditOwed, 0);
    // E-wallets have no credit line of their own; Ubank has no app, so no source.
    expect(byId['viettelmoney'], isNotNull);
    expect(byId.containsKey('viettelmoney_credit'), isFalse);
    expect(byId.containsKey('ubank'), isFalse);
    await db.close();
  });
}
