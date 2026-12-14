import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/fixed_bills/presentation/fixed_bills_screen.dart';

SavedQr bill(String id, CategoryKind kind, AmountMode mode, int? amount) => SavedQr(
  id: id,
  kind: kind,
  name: id,
  iconKey: 'bills',
  payload: '',
  payeeName: '',
  amountMode: mode,
  amount: amount,
  categoryId: 'bills',
  walletId: 'cash',
  repeat: BillRepeat.monthly,
  createdAt: DateTime(2026, 12),
);

void main() {
  test('each kind adds up its known amounts; an item asked each time adds nothing', () {
    final List<SavedQr> bills = <SavedQr>[
      bill('rent', CategoryKind.expense, AmountMode.fixed, 5000000),
      bill('power', CategoryKind.expense, AmountMode.last, 800000),
      bill('shop', CategoryKind.expense, AmountMode.ask, 300000),
      bill('new', CategoryKind.expense, AmountMode.last, null),
      bill('salary', CategoryKind.income, AmountMode.fixed, 25000000),
    ];

    expect(FixedTotalsCard.total(bills, CategoryKind.expense), 5800000);
    expect(FixedTotalsCard.total(bills, CategoryKind.income), 25000000);
    expect(FixedTotalsCard.total(const <SavedQr>[], CategoryKind.income), 0);
  });
}
