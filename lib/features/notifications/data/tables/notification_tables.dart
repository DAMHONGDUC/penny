import 'package:drift/drift.dart';

/// Every notice the app raised, kept so the Notifications screen can list it later (v12). Local only, never synced.
/// A scheduled notice is stored when it is planned with [fireAt] in the future and listed once that time has come.
@DataClassName('InboxRow')
class InboxEntries extends Table {
  TextColumn get id => text()();

  /// The OS notice id it came from, so a replan drops the ones not yet due; null for an in-app event.
  IntColumn get noticeId => integer().nullable()();
  TextColumn get title => text()();
  TextColumn get body => text()();

  /// Where a tap leads, as `NoticePayload` writes it.
  TextColumn get payload => text()();

  /// The money the notice is about; null when it carries none.
  IntColumn get amount => integer().nullable()();

  /// `none`, `out` or `income`: the colour the amount is shown in.
  TextColumn get flow => text().withDefault(const Constant('none'))();
  DateTimeColumn get fireAt => dateTime()();

  /// Null until the user has seen it.
  DateTimeColumn get readAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
