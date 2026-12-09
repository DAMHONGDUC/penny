import 'package:drift/drift.dart';

/// One expense or income. Category name and icon are a snapshot taken at save time.
@DataClassName('TransactionRow')
class LedgerTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get monthKey => text()();
  TextColumn get kind => text()();
  IntColumn get amount => integer()();
  TextColumn get categoryId => text()();
  TextColumn get categoryName => text()();
  TextColumn get categoryIcon => text()();
  TextColumn get categoryRole => text()();
  TextColumn get walletId => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Where the money came from. Balances arrive in v1.1.
@DataClassName('WalletRow')
class Wallets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
