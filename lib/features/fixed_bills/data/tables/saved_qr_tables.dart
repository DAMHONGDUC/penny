import 'package:drift/drift.dart';

/// A fixed bill: a static VietQR saved once, with its deadline and reminder choices (PLAN.md §2.8).
@DataClassName('SavedQrRow')
class SavedQrs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();

  /// The raw EMVCo payload, so the same code can be shown to a bank app again.
  TextColumn get payload => text()();
  TextColumn get bankBin => text()();
  TextColumn get accountNumber => text()();
  TextColumn get accountName => text().withDefault(const Constant(''))();

  /// `fixed`, `last` or `ask`.
  TextColumn get amountMode => text()();
  IntColumn get amount => integer().nullable()();
  TextColumn get categoryId => text()();
  TextColumn get walletId => text()();

  /// `monthly`, `quarterly`, `once` or `none`.
  TextColumn get repeat => text()();
  IntColumn get dueDay => integer().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// Days before the due day, comma separated ("1,0").
  TextColumn get remindOffsets => text().withDefault(const Constant('1,0'))();

  /// Minutes after midnight; 540 is 09:00.
  IntColumn get remindMinutes => integer().withDefault(const Constant(540))();
  BoolColumn get remindOverdue => boolean().withDefault(const Constant(true))();

  /// Period key (yyyy-MM of the due date) last marked paid.
  TextColumn get lastPaidPeriod => text().nullable()();
  IntColumn get useCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
