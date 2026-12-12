import 'package:drift/drift.dart';

/// Receipts already used, keyed by `bankKey_txId`, so the same receipt never closes two payments (PLAN.md §1.1 #5).
@DataClassName('ReceiptRow')
class Receipts extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get occurredAt => dateTime().nullable()();

  /// `photo` for now; `share` once the Share Extension lands.
  TextColumn get source => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
