import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/receipt/domain/parsed_receipt.dart';
import 'package:penny/features/receipt/domain/receipt_parser.dart';

void main() {
  test('Vietcombank: amount with commas, date and seconds, reference number', () {
    final ParsedReceipt receipt = ReceiptParser.parse(<String>[
      'Vietcombank',
      'Chuyển tiền thành công',
      '1,250,000 VND',
      'Thời gian 09/12/2026 14:32:10',
      'Số tham chiếu 5123ABC678',
      'Người nhận NGUYEN VAN A',
    ]);

    expect(receipt.bank, 'vcb');
    expect(receipt.amount, 1250000);
    expect(receipt.time, DateTime(2026, 12, 9, 14, 32, 10));
    expect(receipt.key, 'vcb_5123ABC678');
  });

  test('Techcombank: dotted amount after a minus, code on the next line', () {
    final ParsedReceipt receipt = ReceiptParser.parse(<String>[
      'Techcombank',
      '- 85.000 VND',
      'Ngày giao dịch 09/12/2026 08:15',
      'Mã giao dịch',
      'FT26343123456789',
    ]);

    expect(receipt.bank, 'tcb');
    expect(receipt.amount, 85000);
    expect(receipt.time, DateTime(2026, 12, 9, 8, 15));
    expect(receipt.code, 'FT26343123456789');
  });

  test('MB: a labelled amount wins over the account number, time before the date', () {
    final ParsedReceipt receipt = ReceiptParser.parse(<String>[
      'MB Bank',
      'Tài khoản 0011004455667',
      'Số tiền: 320,000',
      '14:05 - 09/12/2026',
      'Mã giao dịch: 123456789',
    ]);

    expect(receipt.bank, 'mb');
    expect(receipt.amount, 320000);
    expect(receipt.time, DateTime(2026, 12, 9, 14, 5));
    expect(receipt.key, 'mb_123456789');
  });

  test('a picture with no amount and no code gives neither', () {
    final ParsedReceipt receipt = ReceiptParser.parse(<String>['Ảnh chụp màn hình', 'Không có gì']);

    expect(receipt.amount, isNull);
    expect(receipt.time, isNull);
    expect(receipt.key, isNull);
  });
}
