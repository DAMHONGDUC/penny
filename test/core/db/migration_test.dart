import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('v2 upgrades to exactly the v3 schema', () async {
    final InitializedSchema schema = await verifier.schemaAt(2);
    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());

    await verifier.migrateAndValidate(db, 3);
    await db.close();
  });

  test('v1 upgrades to exactly the v2 schema', () async {
    final InitializedSchema schema = await verifier.schemaAt(1);
    final AppDatabase db = AppDatabase.forTesting(schema.newConnection());

    await verifier.migrateAndValidate(db, 2);
    await db.close();
  });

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
    expect(await db.select(db.savedQrs).get(), isEmpty);
    await db.close();
  });
}
