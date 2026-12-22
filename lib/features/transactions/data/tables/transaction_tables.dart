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
  /// The description under the title (named note before v11).
  TextColumn get note => text().withDefault(const Constant(''))();

  /// What the user calls it; empty shows the category's name (v11).
  TextColumn get title => text().withDefault(const Constant(''))();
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

  /// The app it was bought on (Shopee, Grab...), by its id in TransactionPlatforms; null for none (v21).
  TextColumn get platformId => text().nullable()();

  /// Where it was spent: the place's name, and its coordinates when it came from the phone's location (v27).
  TextColumn get placeName => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Where the money came from: a seeded source, or one the user added (v8).
@DataClassName('WalletRow')
class Wallets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();

  /// `standard`, or `credit` for a credit card the user pays off (v8).
  TextColumn get kind => text().withDefault(const Constant('standard'))();

  /// A credit card's debt as the user last set it; spending and payments after [creditOwedAt] move it (v8).
  IntColumn get creditOwed => integer().nullable()();
  DateTimeColumn get creditOwedAt => dateTime().nullable()();

  /// Left out of the pickers; it stays listed on Sources and on what already uses it (v14).
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
