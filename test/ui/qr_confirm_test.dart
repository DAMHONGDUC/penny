import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/payment_methods/presentation/wallet_mark.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/features/qr/domain/payment_qr.dart';

import '../helpers/qr_codes.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('the confirm screen names the bank, the full account number, the holder and where the amount came from', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970432', accountNumber: '0987654321', payeeName: 'TRAN THI BINH', amount: 85000));

    await app.open(tester, AppRoutes.qrConfirm, extra: qr);
    expect(find.text('VPBank'), findsOneWidget);
    expect(find.text('0987654321'), findsOneWidget);
    expect(find.text('TRAN THI BINH'), findsWidgets);
    expect(find.text('85.000'), findsOneWidget);
    expect(find.text('Số tiền có sẵn trong mã QR'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a code without a holder name or a known bank says so', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '999999', accountNumber: '123'));

    await app.open(tester, AppRoutes.qrConfirm, extra: qr);
    expect(find.text('Mã ngân hàng 999999'), findsWidgets);
    expect(find.text('Không có trong mã'), findsOneWidget);
    expect(find.text('Số tiền có sẵn trong mã QR'), findsNothing);
    await app.close(tester);
  });

  testWidgets('a code from another network shows its payee, with no bank or account rows', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final PaymentQr qr = PaymentQrReader.read(QrCodes.emv(accountTag: '26', account: '0011com.example0108SHOP0001', payeeName: 'CAFE MOT', amount: 45000));

    await app.open(tester, AppRoutes.qrConfirm, extra: qr);
    expect(find.text('CAFE MOT'), findsOneWidget);
    expect(find.text('45.000'), findsOneWidget);
    expect(find.text('Số tài khoản'), findsNothing);
    expect(find.text('Ngân hàng'), findsNothing);
    await app.close(tester);
  });

  testWidgets('any other QR text still opens the confirm screen, payee unknown', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.qrConfirm, extra: PaymentQrReader.read('https://example.com/pay?id=1'));
    expect(find.text('Xác nhận thanh toán'), findsOneWidget);
    expect(find.text('Không rõ người nhận'), findsOneWidget);
    expect(find.text('Số tiền có sẵn trong mã QR'), findsNothing);
    await app.close(tester);
  });

  testWidgets('picking where to pay from applies at once: no Save, the sheet closes', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789'));

    await app.open(tester, AppRoutes.qrConfirm, extra: qr);
    expect(find.text('Lưu & mở Vietcombank'), findsOneWidget);
    // The last one: the payee card above also names the bank.
    await tester.tap(find.text('Vietcombank').last);
    await TestApp.settle(tester);
    expect(find.text('Đổi nguồn tiền'), findsOneWidget);
    expect(find.text('Lưu'), findsNothing);
    // Cash keeps its notes icon; each bank and e-wallet wears its own brand mark.
    expect(find.byIcon(AppIcons.cash), findsOneWidget);
    expect(find.byType(WalletMark), findsWidgets);

    await tester.tap(find.text('MoMo'));
    await TestApp.settle(tester);
    expect(find.text('Đổi nguồn tiền'), findsNothing);
    expect(find.text('Lưu & mở MoMo'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('with mock scan on, opening the scanner lands on the confirm screen', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: <String, Object>{PreferenceKeys.mockScan: true});

    await app.open(tester, AppRoutes.scan);
    await tester.pump(const Duration(seconds: 1));
    await TestApp.settle(tester);
    expect(find.text('Xác nhận thanh toán'), findsOneWidget);
    expect(find.text('NGUYEN VAN AN'), findsWidgets);
    await app.close(tester);
  });
}
