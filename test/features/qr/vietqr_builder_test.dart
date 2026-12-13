import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/qr/domain/payment_qr.dart';
import 'package:penny/features/qr/domain/vietqr_builder.dart';

import '../../helpers/qr_codes.dart';

void main() {
  test('a static transfer code is rebuilt with the amount and reads back the same payee', () {
    final PaymentQr scanned = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789', payeeName: 'CHU NHA'));
    final PaymentQr handed = PaymentQrReader.read(VietQrBuilder.forPayment(scanned, 4500000)!);

    expect(handed.amount, 4500000);
    expect(handed.bankBin, '970436');
    expect(handed.accountNumber, '0123456789');
    expect(handed.payeeName, 'CHU NHA');
    expect(handed.isDynamic, isTrue);
  });

  test('a code that already carries the amount is handed over as scanned', () {
    final String payload = QrCodes.bankTransfer(bankBin: '970415', accountNumber: '1122334455', amount: 620000, purpose: 'TIEN DIEN');

    expect(VietQrBuilder.forPayment(PaymentQrReader.read(payload), 620000), payload);
  });

  test('the builder matches the test helper byte for byte, CRC included', () {
    expect(
      VietQrBuilder.transfer(bankBin: '970436', accountNumber: '0123456789', payeeName: 'A', amount: 1000, purpose: 'X'),
      QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789', payeeName: 'A', amount: 1000, purpose: 'X'),
    );
  });

  test('a code with no bank account cannot be rebuilt', () {
    expect(VietQrBuilder.forPayment(PaymentQrReader.read('hello'), 1000), isNull);
  });
}
