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

  /// The category's picked colour at save time; null follows [categoryIcon] (v4).
  IntColumn get categoryTone => integer().nullable()();
  TextColumn get walletId => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// `paid`, or `pending` while a QR payment waits for the user's "did you pay?" (v2).
  TextColumn get status => text().withDefault(const Constant('paid'))();

  /// The fixed bill this paid, if any (v2).
  TextColumn get savedQrId => text().nullable()();

  /// Bill photo and its thumbnail, relative to the app documents folder (v2).
  TextColumn get billPhotoPath => text().nullable()();
  TextColumn get billThumbPath => text().nullable()();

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
