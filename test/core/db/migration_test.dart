import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/data/default_categories.dart';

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
import 'generated/schema_v14.dart' as v14;
import 'generated/schema_v19.dart' as v19;
import 'generated/schema_v22.dart' as v22;
import 'generated/schema_v24.dart' as v24;
import 'generated/schema_v20.dart' as v20;
import 'generated/schema_v25.dart' as v25;
import 'generated/schema_v26.dart' as v26;
import 'generated/schema_v27.dart' as v27;

void main() {
  late SchemaVerifier verifier;
  final Iterable<String> expenseV25 = DefaultCategories.addedV25.where((String id) => !id.startsWith('income_'));

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // The app always migrates to its current version, so every older schema is checked against it.
  for (final int from in <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 19, 20, 21, 22, 23, 24, 25, 26, 27]) {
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
    // v24's threshold starts on.
    expect(budget.alertAt50, isTrue);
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

    expect(await order(thisMonth), <String>['food', 'travel', 'gifts', 'health', 'invest', 'sport', 'ai', 'coffee', 'beauty', 'pets', 'kids', ...expenseV25, 'other']);
    expect(await order(pastMonth), <String>['food', 'health', 'gifts', 'other']);
    final List<CategoryTemplateRow> templates = await (db.select(db.categoryTemplates)
          ..where(($CategoryTemplatesTable c) => c.kind.equals('expense'))
          ..orderBy(<OrderClauseGenerator<$CategoryTemplatesTable>>[($CategoryTemplatesTable c) => OrderingTerm(expression: c.sortOrder)]))
        .get();
    expect(templates.map((CategoryTemplateRow r) => r.id), <String>['food', 'travel', 'gifts', 'health', 'invest', 'sport', 'ai', 'coffee', 'beauty', 'pets', 'kids', ...expenseV25, 'other']);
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

    expect(templates.map((CategoryTemplateRow r) => r.id), <String>['food', 'my-trip', 'health', 'invest', 'sport', 'ai', 'coffee', 'beauty', 'pets', 'kids', ...expenseV25]);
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

  test('v8 on: the shipped credit lines join after the sources already there, owing nothing', () async {
    final InitializedSchema schema = await verifier.schemaAt(8);
    final v8.DatabaseAtV8 old = v8.DatabaseAtV8(schema.newConnection());

    for (final (int index, String id) in <String>['cash', 'vcb', 'vietinbank', 'momo', 'mine'].indexed) {
      await old.into(old.wallets).insert(v8.WalletsCompanion.insert(id: id, name: id, sortOrder: index));
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<WalletRow> rows = await (db.select(db.wallets)..orderBy(<OrderClauseGenerator<$WalletsTable>>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)])).get();

    expect(rows.map((WalletRow w) => w.id), <String>['cash', 'vcb', 'vietinbank', 'momo', 'mine', 'vietinbank_credit', 'momo_later']);
    expect(rows.skip(5).map((WalletRow w) => (w.kind, w.creditOwed)), everyElement(('credit', 0)));
    expect(rows.map((WalletRow w) => w.hidden), everyElement(isFalse));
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

  test('v13 on: the shipped sources join, shown, after the sources already there', () async {
    final InitializedSchema schema = await verifier.schemaAt(13);
    final v13.DatabaseAtV13 old = v13.DatabaseAtV13(schema.newConnection());

    for (final (int index, String id) in <String>['cash', 'vcb', 'mine'].indexed) {
      await old.into(old.wallets).insert(v13.WalletsCompanion.insert(id: id, name: id, sortOrder: index));
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<WalletRow> rows = await (db.select(db.wallets)..orderBy(<OrderClauseGenerator<$WalletsTable>>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)])).get();

    expect(rows.map((WalletRow w) => w.id), <String>['cash', 'vcb', 'mine', 'vietinbank', 'momo', 'vietinbank_credit', 'momo_later']);
    expect(rows.map((WalletRow w) => w.hidden), everyElement(isFalse));
    await db.close();
  });

  test('v14 to v15: the dropped sources go unless a transaction or fixed bill uses them; the user\'s own stay', () async {
    final InitializedSchema schema = await verifier.schemaAt(14);
    final v14.DatabaseAtV14 old = v14.DatabaseAtV14(schema.newConnection());
    final int seconds = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;

    for (final (int index, String id) in <String>['cash', 'vcb', 'bidv', 'bidv_credit', 'tcb', 'tcb_credit', 'mbbank', 'mbbank_credit', 'mine'].indexed) {
      await old.into(old.wallets).insert(v14.WalletsCompanion.insert(id: id, name: id, sortOrder: index));
    }
    // BIDV paid a card payment onto Techcombank Credit; MB Bank pays a fixed bill.
    await old.into(old.ledgerTransactions).insert(
          v14.LedgerTransactionsCompanion.insert(
            id: 't1',
            monthKey: '2026-12',
            kind: 'expense',
            amount: 85000,
            categoryId: 'card_payment',
            categoryName: 'Trả thẻ',
            categoryIcon: 'card',
            categoryRole: 'cardPayment',
            walletId: 'bidv',
            toWalletId: const Value<String?>('tcb_credit'),
            occurredAt: seconds,
            createdAt: seconds,
            updatedAt: seconds,
          ),
        );
    await old.into(old.savedQrs).insert(
          v14.SavedQrsCompanion.insert(
            id: 'b1',
            name: 'Internet',
            iconKey: 'bills',
            payload: '',
            amountMode: 'last',
            categoryId: 'bills',
            walletId: 'mbbank',
            repeat: 'monthly',
            createdAt: seconds,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final Set<String> ids = (await db.select(db.wallets).get()).map((WalletRow w) => w.id).toSet();

    expect(ids, <String>{'cash', 'vcb', 'bidv', 'tcb_credit', 'mbbank', 'mine'});
    await db.close();
  });


  test('v19 to v20: card payments become expenses in Other, their card incomes go, the category leaves', () async {
    final InitializedSchema schema = await verifier.schemaAt(19);
    final v19.DatabaseAtV19 old = v19.DatabaseAtV19(schema.newConnection());
    final int at = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;

    await old.into(old.categoryTemplates).insert(
          v19.CategoryTemplatesCompanion.insert(id: 'other', name: 'Khác', iconKey: 'other', kind: 'expense', role: 'spending', sortOrder: 9, inDailyBudget: 1),
        );
    await old.into(old.categoryTemplates).insert(
          v19.CategoryTemplatesCompanion.insert(id: 'card_payment', name: 'Trả nợ thẻ', iconKey: 'card', kind: 'expense', role: 'cardPayment', sortOrder: 8, inDailyBudget: 0),
        );
    for (final (String id, String kind, String wallet) in <(String, String, String)>[('pay', 'expense', 'vcb'), ('pay:card', 'income', 'visa')]) {
      await old.into(old.ledgerTransactions).insert(
            v19.LedgerTransactionsCompanion.insert(
              id: id,
              monthKey: '2026-12',
              kind: kind,
              amount: 10000000,
              categoryId: 'card_payment',
              categoryName: 'Trả nợ thẻ',
              categoryIcon: 'card',
              categoryRole: 'cardPayment',
              walletId: wallet,
              occurredAt: at,
              createdAt: at,
              updatedAt: at,
              toWalletId: Value<String?>(kind == 'expense' ? 'visa' : null),
            ),
          );
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<TransactionRow> rows = await db.select(db.ledgerTransactions).get();

    expect(rows.map((TransactionRow r) => (r.id, r.kind, r.categoryId, r.categoryName, r.categoryRole, r.walletId)), <(String, String, String, String, String, String)>[
      ('pay', 'expense', 'other', 'Khác', 'spending', 'vcb'),
    ]);
    expect((await db.select(db.categoryTemplates).get()).map((CategoryTemplateRow c) => c.id), isNot(contains('card_payment')));
    await db.close();
  });

  test('v22 to v23: the catch-all Khác becomes Chưa rõ; a name the user typed stays', () async {
    final InitializedSchema schema = await verifier.schemaAt(22);
    final v22.DatabaseAtV22 old = v22.DatabaseAtV22(schema.newConnection());

    await old.into(old.categoryTemplates).insert(
          v22.CategoryTemplatesCompanion.insert(id: 'other', name: 'Khác', iconKey: 'other', kind: 'expense', role: 'spending', sortOrder: 9, inDailyBudget: 1),
        );
    await old.into(old.categoryTemplates).insert(
          v22.CategoryTemplatesCompanion.insert(id: 'other_income', name: 'Linh tinh', iconKey: 'other', kind: 'income', role: 'spending', sortOrder: 9, inDailyBudget: 1),
        );
    await old.into(old.monthCategories).insert(
          v22.MonthCategoriesCompanion.insert(
            monthKey: '2026-12',
            id: 'other',
            name: 'Khác',
            iconKey: 'other',
            kind: 'expense',
            role: 'spending',
            sortOrder: 9,
            inDailyBudget: 1,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final Map<String, String> templates = <String, String>{
      for (final CategoryTemplateRow c in await db.select(db.categoryTemplates).get()) c.id: c.name,
    };
    final List<MonthCategoryRow> month = await db.select(db.monthCategories).get();

    expect(templates['other'], 'Chưa rõ');
    expect(templates['other_income'], 'Linh tinh');
    expect(month.single.name, 'Chưa rõ');
    await db.close();
  });

  test('v24 to v25: the wider set joins before "Chưa rõ", without a second one of a name the user already made', () async {
    final InitializedSchema schema = await verifier.schemaAt(24);
    final v24.DatabaseAtV24 old = v24.DatabaseAtV24(schema.newConnection());

    for (final (int i, (String id, String name)) in <(String, String)>[('food', 'Ăn uống'), ('mine', 'nhà hàng'), ('other', 'Chưa rõ')].indexed) {
      await old.into(old.categoryTemplates).insert(
            v24.CategoryTemplatesCompanion.insert(id: id, name: name, iconKey: 'food', kind: 'expense', role: 'spending', sortOrder: i, inDailyBudget: 1),
          );
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final List<CategoryTemplateRow> rows = await (db.select(db.categoryTemplates)
          ..orderBy(<OrderClauseGenerator<$CategoryTemplatesTable>>[($CategoryTemplatesTable c) => OrderingTerm(expression: c.sortOrder)]))
        .get();
    final List<String> expense = <String>[for (final CategoryTemplateRow r in rows) if (r.kind == 'expense') r.id];

    expect(expense, isNot(contains('restaurant')));
    expect(expense, containsAll(<String>['grocery', 'electric', 'fine']));
    expect(expense.last, 'other');
    expect(rows.map((CategoryTemplateRow r) => r.id), containsAll(DefaultCategories.addedV25.where((String id) => id.startsWith('income_'))));
    await db.close();
  });

  test('v25 to v26: the wide set moves to Secondary, the everyday ones and the user\'s own stay in Main', () async {
    final InitializedSchema schema = await verifier.schemaAt(25);
    final v25.DatabaseAtV25 old = v25.DatabaseAtV25(schema.newConnection());

    for (final (int i, String id) in <String>['food', 'mine', 'restaurant', 'other'].indexed) {
      await old.into(old.categoryTemplates).insert(
            v25.CategoryTemplatesCompanion.insert(id: id, name: id, iconKey: 'food', kind: 'expense', role: 'spending', sortOrder: i, inDailyBudget: 1),
          );
      await old.into(old.monthCategories).insert(
            v25.MonthCategoriesCompanion.insert(monthKey: '2026-12', id: id, name: id, iconKey: 'food', kind: 'expense', role: 'spending', sortOrder: i, inDailyBudget: 1),
          );
    }
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());

    expect((await db.select(db.categoryTemplates).get()).where((CategoryTemplateRow r) => r.secondary).map((CategoryTemplateRow r) => r.id), <String>['restaurant']);
    expect((await db.select(db.monthCategories).get()).where((MonthCategoryRow r) => r.secondary).map((MonthCategoryRow r) => r.id), <String>['restaurant']);
    await db.close();
  });

  test('v20 to v27: a transaction is kept and starts with no place', () async {
    final InitializedSchema schema = await verifier.schemaAt(20);
    final v20.DatabaseAtV20 old = v20.DatabaseAtV20(schema.newConnection());
    final int at = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;

    await old.into(old.ledgerTransactions).insert(
          v20.LedgerTransactionsCompanion.insert(
            id: 't1',
            monthKey: '2026-12',
            kind: 'expense',
            amount: 45000,
            categoryId: 'food',
            categoryName: 'Ăn uống',
            categoryIcon: 'food',
            categoryRole: 'spending',
            walletId: 'cash',
            occurredAt: at,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final TransactionRow row = await db.select(db.ledgerTransactions).getSingle();

    expect((row.id, row.amount, row.platformId, row.placeName, row.latitude, row.longitude), ('t1', 45000, null, null, null, null));
    await db.close();
  });

  test('v26 to v27: a transaction is kept and starts with no place', () async {
    final InitializedSchema schema = await verifier.schemaAt(26);
    final v26.DatabaseAtV26 old = v26.DatabaseAtV26(schema.newConnection());
    final int at = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;

    await old.into(old.ledgerTransactions).insert(
          v26.LedgerTransactionsCompanion.insert(
            id: 't1',
            monthKey: '2026-12',
            kind: 'expense',
            amount: 45000,
            categoryId: 'food',
            categoryName: 'Ăn uống',
            categoryIcon: 'food',
            categoryRole: 'spending',
            walletId: 'cash',
            occurredAt: at,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());
    final TransactionRow row = await db.select(db.ledgerTransactions).getSingle();

    expect((row.id, row.amount, row.platformId, row.placeName, row.latitude, row.longitude), ('t1', 45000, null, null, null, null));
    await db.close();
  });

  test('v27 to v28: a transaction is kept and the chat starts empty', () async {
    final InitializedSchema schema = await verifier.schemaAt(27);
    final v27.DatabaseAtV27 old = v27.DatabaseAtV27(schema.newConnection());
    final int at = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;

    await old.into(old.ledgerTransactions).insert(
          v27.LedgerTransactionsCompanion.insert(
            id: 't1',
            monthKey: '2026-12',
            kind: 'expense',
            amount: 45000,
            categoryId: 'food',
            categoryName: 'Ăn uống',
            categoryIcon: 'food',
            categoryRole: 'spending',
            walletId: 'cash',
            occurredAt: at,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old.close();

    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());

    expect((await db.select(db.ledgerTransactions).getSingle()).amount, 45000);
    expect(await db.select(db.quickNoteMessages).get(), isEmpty);
    await db.close();
  });
}
