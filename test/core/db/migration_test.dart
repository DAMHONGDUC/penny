import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';

import 'generated/schema.dart';
import 'package:drift/drift.dart' show Value;
import 'package:penny/features/qr/domain/payment_qr.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // The app always migrates to its current version, so every older schema is checked against it.
  for (final int from in <int>[1, 2, 3, 4, 5]) {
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
}
