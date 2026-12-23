import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/bill_scan/domain/bill_parser.dart';
import 'package:penny/features/bill_scan/domain/bill_reading.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 23, 14);

  test('the total to pay is taken over the goods, the discount and the cash', () {
    final BillReading bill = BillParser.parse(<String>[
      'WINMART+ NGUYỄN TRÃI',
      'Địa chỉ: 12 Nguyễn Trãi',
      'HOÁ ĐƠN BÁN HÀNG',
      'Ngày: 20/12/2026 18:45',
      'Sữa tươi 1L   32.000',
      'Tổng cộng: 132.000',
      'Giảm giá: 12.000',
      'Tổng thanh toán: 120.000đ',
      'Tiền khách đưa: 200.000',
      'Tiền thừa: 80.000',
    ], now);

    expect((bill.total, bill.shop, bill.at), (120000, 'WINMART+ NGUYỄN TRÃI', DateTime(2026, 12, 20, 18, 45)));
  });

  test('a figure read on the line under its label counts', () {
    expect(BillParser.parse(<String>['Phở Thìn', 'TỔNG CỘNG', '85,000 đ'], now).total, 85000);
    expect(BillParser.parse(<String>['Phở Thìn', 'TỔNG CỘNG', 'Bàn 5 85,000'], now).total, isNull);
  });

  test('what is not there stays empty', () {
    expect(BillParser.parse(<String>['Một tấm biển', 'Cấm đỗ xe'], now).isEmpty, isTrue);
    expect(BillParser.parse(<String>[], now).isEmpty, isTrue);
    expect(BillParser.parse(<String>['Quán A', 'Tổng: 50.000', '31/02/2026'], now).at, isNull);
    expect(BillParser.parse(<String>['Quán A', 'Tổng: 50.000', '20/12/2027'], now).at, isNull);
  });
}
