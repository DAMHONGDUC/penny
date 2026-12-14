import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:penny/core/db/app_database.dart';

/// Shared setup: a fresh in-memory database, seeded like a first launch.
final class TestDatabase {
  static AppDatabase open() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    return AppDatabase.forTesting(NativeDatabase.memory());
  }

  /// Takes out the starter fixed items, for tests that build their fixed items list from empty.
  static Future<void> dropStarterBills(AppDatabase db) => db.delete(db.savedQrs).go();
}
