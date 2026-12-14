import 'package:drift/drift.dart';

/// A recurring income or expense (a fixed bill): an optional static payment code, with its deadline and reminder choices (PLAN.md §2.8).
@DataClassName('SavedQrRow')
class SavedQrs extends Table {
  TextColumn get id => text()();

  /// `expense` or `income`; added in v10, so older rows are expenses.
  TextColumn get kind => text().withDefault(const Constant('expense'))();
  TextColumn get name => text()();

  /// Optional; added in v13.
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get iconKey => text()();

  /// The raw code text, so the same code can be shown again; bank and account, if any, are read from it.
  TextColumn get payload => text()();
  TextColumn get payeeName => text().withDefault(const Constant(''))();

  /// `fixed`, `last` or `ask`.
  TextColumn get amountMode => text()();
  IntColumn get amount => integer().nullable()();
  TextColumn get categoryId => text()();
  TextColumn get walletId => text()();

  /// `monthly`, `quarterly`, `once` or `none`.
  TextColumn get repeat => text()();
  IntColumn get dueDay => integer().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// The master switch for this bill's reminders.
  BoolColumn get remindOn => boolean().withDefault(const Constant(true))();

  /// Days before the due day, comma separated ("1,0").
  TextColumn get remindOffsets => text().withDefault(const Constant('1,0'))();

  /// Minutes after midnight; 540 is 09:00.
  IntColumn get remindMinutes => integer().withDefault(const Constant(540))();
  BoolColumn get remindOverdue => boolean().withDefault(const Constant(true))();

  /// Period key (yyyy-MM of the due date) last marked paid.
  TextColumn get lastPaidPeriod => text().nullable()();
  IntColumn get useCount => integer().withDefault(const Constant(0))();

  /// Place in its kind's list once the user has reordered it; added in v22. Null rows follow, most used first.
  IntColumn get sortOrder => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
