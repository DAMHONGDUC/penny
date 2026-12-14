import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';

SavedQr rent() => SavedQr(
  id: 'rent',
  kind: CategoryKind.expense,
  name: 'Rent',
  iconKey: 'housing',
  payload: '',
  payeeName: '',
  amountMode: AmountMode.fixed,
  amount: 5000000,
  categoryId: 'housing',
  walletId: 'cash',
  repeat: BillRepeat.monthly,
  dueDay: 5,
  createdAt: DateTime(2026),
);

void main() {
  test('undoing the only payment leaves the bill never paid', () {
    final SavedQr undone = rent().paidFor('2026-12').unpaidLast();

    expect(undone.lastPaidPeriod, isNull);
    expect(undone.useCount, 0);
  });

  test('undoing a later payment falls back to the month before it, across a year', () {
    final SavedQr undone = rent().paidFor('2026-12').paidFor('2027-01').unpaidLast();

    expect(undone.lastPaidPeriod, '2026-12');
    expect(undone.useCount, 1);
  });

  test('a bill never paid has nothing to undo', () {
    expect(rent().unpaidLast().lastPaidPeriod, isNull);
    expect(rent().unpaidLast().useCount, 0);
  });
}
