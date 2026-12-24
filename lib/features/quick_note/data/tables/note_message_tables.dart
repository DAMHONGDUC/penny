import 'package:drift/drift.dart';

/// The quick note chat: each sentence the user sent and the cards it gave (PLAN.md §2.11).
@DataClassName('QuickNoteMessageRow')
class QuickNoteMessages extends Table {
  TextColumn get id => text()();
  TextColumn get message => text()();
  DateTimeColumn get sentAt => dateTime()();

  /// The cards as JSON (`NoteMessageCodec`); read and written whole, never queried into.
  TextColumn get cards => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
