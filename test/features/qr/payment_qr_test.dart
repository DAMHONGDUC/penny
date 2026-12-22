import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/qr/domain/bank_directory.dart';
import 'package:penny/features/qr/domain/payment_qr.dart';

import '../../helpers/qr_codes.dart';

void main() {
  test('the test CRC matches the CRC-16/CCITT-FALSE check value', () {
    expect(QrCodes.crc16('123456789'), '29B1');
  });

  test('a bank transfer code gives its bank, account and payee', () {
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789', payeeName: 'NGUYEN VAN A'));

    expect(qr.isBankTransfer, isTrue);
    expect(qr.bankBin, '970436');
    expect(qr.accountNumber, '0123456789');
    expect(qr.payeeName, 'NGUYEN VAN A');
    expect(qr.amount, isNull);
    expect(qr.isDynamic, isFalse);
    expect(qr.isOneTime, isFalse);
    expect(qr.merchantKey, '970436_0123456789');
  });

  test('an amount with a bill reference is a one-time code', () {
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970415', accountNumber: '111', amount: 250000, reference: 'HD123', purpose: 'Tien dien'));

    expect(qr.amount, 250000);
    expect(qr.reference, 'HD123');
    expect(qr.purpose, 'Tien dien');
    expect(qr.isDynamic, isTrue);
    expect(qr.isOneTime, isTrue);
  });

  test('a code from any other network is read: payee and amount, no bank', () {
    final PaymentQr qr = PaymentQrReader.read(QrCodes.emv(accountTag: '26', account: '0011com.example0108SHOP0001', payeeName: 'CAFE MOT', amount: 45000));

    expect(qr.isBankTransfer, isFalse);
    expect(qr.payeeName, 'CAFE MOT');
    expect(qr.amount, 45000);
    expect(qr.merchantKey, startsWith('qr_'));
  });

  test('the same shop keeps its key whatever the amount', () {
    PaymentQr shop(int amount) => PaymentQrReader.read(QrCodes.emv(accountTag: '26', account: '0011com.example0108SHOP0001', amount: amount));

    expect(shop(45000).merchantKey, shop(90000).merchantKey);
    expect(shop(45000).merchantKey, isNot(PaymentQrReader.read(QrCodes.emv(accountTag: '26', account: '0011com.example0108SHOP0002')).merchantKey));
  });

  test('a URL or a broken code is still a payment, with nothing filled in', () {
    for (final String raw in <String>['https://example.com/pay?id=1', '000201010211385', '  some text  ']) {
      final PaymentQr qr = PaymentQrReader.read(raw);

      expect(qr.payload, raw.trim());
      expect(qr.payeeName, isNull);
      expect(qr.amount, isNull);
      expect(qr.isBankTransfer, isFalse);
      // Safe as a document id: no slash, whatever the text held.
      expect(qr.merchantKey, matches(RegExp(r'^qr_[0-9a-f]+$')));
    }
  });

  test('bank directory names a BIN and builds the bank app link', () {
    expect(BankDirectory.byBin('970436')?.name, 'Vietcombank');
    expect(BankDirectory.byBin(null), isNull);
    expect(BankDirectory.deeplink('vcb').toString(), 'vietcombankmobile://');
    expect(BankDirectory.deeplink('momo').toString(), 'momo://');
    expect(BankDirectory.deeplink('cash'), isNull);

    // MoMo takes the whole code in its link and must read back exactly what was scanned; the others just open.
    const String code = '00020101 5913CA PHE A&B+C#1=x';
    final Uri momo = BankDirectory.deeplink('momo', code: code)!;

    expect(momo.toString(), startsWith('momo://?action=shareExtension&code='));
    expect(momo.queryParameters, <String, String>{'action': 'shareExtension', 'code': code});
    expect(momo.toString(), isNot(contains('+')));
    expect(BankDirectory.deeplink('vcb', code: code).toString(), 'vietcombankmobile://');
  });
}
