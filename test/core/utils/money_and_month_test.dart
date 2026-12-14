import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/utils/amount_input_formatter.dart';
import 'package:penny/core/utils/money_utils.dart';
import 'package:penny/core/utils/month_utils.dart';

void main() {
  test('amounts group with dots and read back the same', () {
    expect(MoneyUtils.format(1250000), '1.250.000');
    expect(MoneyUtils.parse('1.250.000'), 1250000);
    expect(MoneyUtils.parse(''), isNull);
    expect(MoneyUtils.signed(85000, isIncome: false), '−85.000');
  });

  test('the amount field groups as the user types and stops at 999.999.999', () {
    final AmountInputFormatter formatter = AmountInputFormatter();
    final TextEditingValue grouped = formatter.formatEditUpdate(TextEditingValue.empty, const TextEditingValue(text: '85000'));
    final TextEditingValue atCap = formatter.formatEditUpdate(grouped, const TextEditingValue(text: '999999999'));
    final TextEditingValue overCap = formatter.formatEditUpdate(atCap, const TextEditingValue(text: '1000000000'));
    final TextEditingValue huge = formatter.formatEditUpdate(grouped, const TextEditingValue(text: '123456789012345678901234'));

    expect(AmountInputFormatter.maxAmount, 999999999);
    expect(grouped.text, '85.000');
    expect(atCap.text, '999.999.999');
    expect(overCap.text, '999.999.999');
    expect(huge.text, '85.000');
  });

  test('month keys step across the year boundary', () {
    expect(MonthUtils.keyOf(DateTime(2026, 12, 31, 23, 59)), '2026-12');
    expect(MonthUtils.next('2026-12'), '2027-01');
    expect(MonthUtils.previous('2027-01'), '2026-12');
  });

  test('parseWallet reads the amount Wallet hands to Shortcuts', () {
    expect(MoneyUtils.parseWallet('₫314.000'), 314000);
    expect(MoneyUtils.parseWallet('314.000 ₫'), 314000);
    expect(MoneyUtils.parseWallet('VND 1,250,000.00'), 1250000);
    expect(MoneyUtils.parseWallet('₫1.250.000,00'), 1250000);
    expect(MoneyUtils.parseWallet('AMOUNT'), isNull);
  });
}
