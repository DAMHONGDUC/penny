import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/budget/data/local_budget_repository.dart';
import 'package:penny/features/demo/data/demo_seeder.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  final DateTime now = DateTime(2026, 12, 9, 18);

  setUp(() => db = TestDatabase.open());
  tearDown(() => db.close());

  test('three months of activity, two fixed bills, a budget and one pending payment', () async {
    await DemoSeeder.seed(db, now: now);
    final List<TransactionRecord> all = await LocalTransactionRepository(db).listBetween(DateTime(2026, 10), DateTime(2026, 12, 10));
    final List<SavedQr> bills = await LocalSavedQrRepository(db).all();

    expect(all.where((TransactionRecord r) => r.occurredAt.month == 10), isNotEmpty);
    expect(all.where((TransactionRecord r) => r.occurredAt.isAfter(now)), isEmpty);
    expect(all.where((TransactionRecord r) => r.isPending).length, 1);
    expect(all.where((TransactionRecord r) => r.isIncome).length, 3);
    expect(bills.map((SavedQr b) => b.name), containsAll(<String>['Tiền nhà', 'Tiền điện']));
    expect((await LocalBudgetRepository(db).read()).dailyAmount, DemoSeeder.dailyBudget);
  });

  test('seeding again starts fresh instead of doubling', () async {
    await DemoSeeder.seed(db, now: now);
    final int first = (await LocalTransactionRepository(db).listBetween(DateTime(2000), DateTime(2030))).length;

    await DemoSeeder.seed(db, now: now);
    expect((await LocalTransactionRepository(db).listBetween(DateTime(2000), DateTime(2030))).length, first);
  });
}
