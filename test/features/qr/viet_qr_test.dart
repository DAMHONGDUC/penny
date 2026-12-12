import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/qr/domain/bank_directory.dart';
import 'package:penny/features/qr/domain/viet_qr.dart';

void main() {
  test('CRC matches the CRC-16/CCITT-FALSE check value', () {
    expect(VietQrCodec.crc16('123456789'), '29B1');
  });

  test('a static code round-trips with bank, account and name', () {
    final String payload = VietQrCodec.encode(bankBin: '970436', accountNumber: '0123456789', accountName: 'NGUYEN VAN A');
    final VietQr qr = VietQrCodec.parse(payload);

    expect(qr.bankBin, '970436');
    expect(qr.accountNumber, '0123456789');
    expect(qr.accountName, 'NGUYEN VAN A');
    expect(qr.amount, isNull);
    expect(qr.isDynamic, isFalse);
    expect(qr.isOneTime, isFalse);
    expect(qr.merchantKey, '970436_0123456789');
  });

  test('an amount with a bill reference is a one-time code', () {
    final VietQr qr = VietQrCodec.parse(VietQrCodec.encode(bankBin: '970415', accountNumber: '111', amount: 250000, reference: 'HD123', purpose: 'Tien dien'));

    expect(qr.amount, 250000);
    expect(qr.reference, 'HD123');
    expect(qr.purpose, 'Tien dien');
    expect(qr.isDynamic, isTrue);
    expect(qr.isOneTime, isTrue);
  });

  test('a changed character fails the checksum', () {
    final String payload = VietQrCodec.encode(bankBin: '970436', accountNumber: '0123456789');
    final String tampered = payload.replaceFirst('0123456789', '0123456788');

    expect(() => VietQrCodec.parse(tampered), throwsA(isA<VietQrInvalid>().having((VietQrInvalid e) => e.problem, 'problem', VietQrProblem.badChecksum)));
  });

  test('a URL or a truncated code is not EMV', () {
    expect(() => VietQrCodec.parse('https://example.com'), throwsA(isA<VietQrInvalid>()));
    expect(() => VietQrCodec.parse('000201010211385'), throwsA(isA<VietQrInvalid>()));
  });

  test('an EMV code from another network is not VietQR', () {
    const String body = '000201010211' '26150011com.example' '5303704' '5802VN' '6304';
    final String payload = body + VietQrCodec.crc16(body);

    expect(() => VietQrCodec.parse(payload), throwsA(isA<VietQrInvalid>().having((VietQrInvalid e) => e.problem, 'problem', VietQrProblem.notVietQr)));
  });

  test('bank directory names a BIN and builds the bank app link', () {
    expect(BankDirectory.byBin('970436')?.name, 'Vietcombank');
    expect(BankDirectory.deeplink('vcb').toString(), 'https://dl.vietqr.io/pay?app=vcb');
    expect(BankDirectory.deeplink('cash'), isNull);
  });
}
