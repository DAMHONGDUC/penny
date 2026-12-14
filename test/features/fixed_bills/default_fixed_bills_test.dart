import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/fixed_bills/data/default_fixed_bills.dart';

import '../../helpers/test_database.dart';

void main() {
  final DefaultFixedBill rent = DefaultFixedBills.all.firstWhere((DefaultFixedBill b) => b.id == 'seed_rent');

  test('a fresh item is never overdue: before the due day it is due this month, after it next month', () {
    expect(rent.paidThrough(DateTime(2026, 12, 3)), '2026-11');
    expect(rent.paidThrough(DateTime(2026, 12, 5, 23)), '2026-11');
    expect(rent.paidThrough(DateTime(2026, 12, 6)), '2026-12');
  });

  test('a new install starts with salary, rent and rent utilities; delete all data brings them back', () async {
    final AppDatabase db = TestDatabase.open();
    addTearDown(db.close);

    final List<SavedQrRow> seeded = await db.select(db.savedQrs).get();
    expect(seeded.map((SavedQrRow r) => r.id), unorderedEquals(<String>['seed_salary', 'seed_rent', 'seed_rent_utilities']));
    expect(seeded.every((SavedQrRow r) => r.amountMode == 'ask' && r.walletId == 'cash' && r.repeat == 'monthly'), isTrue);

    await db.wipe();
    expect(await db.select(db.savedQrs).get(), isEmpty);

    await db.wipe(fixedBills: true);
    expect(await db.select(db.savedQrs).get(), hasLength(3));
  });
}
