import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/qr/domain/payment_qr.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../helpers/qr_codes.dart';
import '../helpers/test_app.dart';

void main() {
  Future<String> addPending(TestApp app, WidgetTester tester) async => (await tester.runAsync(
        () => LocalTransactionRepository(app.db).add(
          TransactionDraft(
            kind: CategoryKind.expense,
            amount: 250000,
            categoryId: 'bills',
            categoryName: 'Hoá đơn',
            categoryIcon: 'bills',
            categoryRole: CategoryRole.spending,
            walletId: 'vcb',
            note: 'Tiền điện',
            occurredAt: DateTime.now(),
            status: TransactionStatus.pending,
          ),
        ),
      ))!;

  testWidgets('daily budget: set from Home, asks for notifications, Home shows today', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.tap(find.text('Đặt ngân sách ngày'));
    await TestApp.settle(tester);
    await tester.tap(find.text('300k'));
    await TestApp.settle(tester);
    expect(find.text('Xoá ngân sách ngày'), findsOneWidget);

    app.container(tester).read(routerProvider).pop();
    await TestApp.settle(tester);
    expect(find.textContaining('Hôm nay'), findsOneWidget);
    expect(find.textContaining('còn 300.000 đ'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('daily budget: a typed amount saves without a Return key', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.tap(find.text('Đặt ngân sách ngày'));
    await TestApp.settle(tester);
    await tester.tap(find.text('MỖI NGÀY TỐI ĐA'));
    await tester.enterText(find.byType(EditableText), '250000');
    await tester.pump(const Duration(seconds: 1));
    await TestApp.settle(tester);
    expect(find.text('Xoá ngân sách ngày'), findsOneWidget);

    app.container(tester).read(routerProvider).pop();
    await TestApp.settle(tester);
    expect(find.textContaining('còn 250.000 đ'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a pending QR payment shows under Needs confirmation until Paid is tapped', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await addPending(app, tester);
    await TestApp.settle(tester);
    expect(find.text('1 khoản chờ xác nhận'), findsOneWidget);

    await tester.tap(find.text('1 khoản chờ xác nhận'));
    await TestApp.settle(tester);
    expect(find.text('Cần xác nhận'), findsOneWidget);
    await tester.tap(find.text('Đã trả').first);
    await TestApp.settle(tester);
    expect(find.text('Đã ghi nhận thanh toán'), findsOneWidget);
    // Nothing left to confirm: the screen closes and Home drops the banner.
    expect(find.text('1 khoản chờ xác nhận'), findsNothing);
    await app.close(tester);
  });

  testWidgets('a pending payment shows the clock, and the paid mark once Paid is tapped', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await addPending(app, tester);
    await TestApp.settle(tester);
    expect(find.byIcon(AppIcons.pending), findsOneWidget);
    expect(find.byIcon(AppIcons.paid), findsNothing);

    await tester.tap(find.text('1 khoản chờ xác nhận'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Đã trả').first);
    await TestApp.settle(tester);
    expect(find.byIcon(AppIcons.paid), findsOneWidget);
    expect(find.byIcon(AppIcons.pending), findsNothing);
    await app.close(tester);
  });

  testWidgets('Not this one removes the pending payment', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await addPending(app, tester);
    await TestApp.settle(tester);
    await tester.tap(find.text('1 khoản chờ xác nhận'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Không phải'));
    await TestApp.settle(tester);
    expect(find.text('1 khoản chờ xác nhận'), findsNothing);
    await app.close(tester);
  });

  testWidgets('a one-time code cannot become a fixed bill', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789', amount: 150000, reference: 'HD1'));

    await app.open(tester, AppRoutes.qrConfirm, extra: qr);
    expect(find.text('Xác nhận thanh toán'), findsOneWidget);
    expect(find.text('150.000'), findsOneWidget);
    await TestApp.scrollTo(tester, find.textContaining('chỉ dùng cho một lần'));
    expect(find.textContaining('chỉ dùng cho một lần'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the fixed bill switch on a static code saves the bill', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final PaymentQr qr = PaymentQrReader.read(QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789', payeeName: 'CHU NHA'));

    await app.open(tester, AppRoutes.qrConfirm, extra: qr);
    await TestApp.scrollTo(tester, find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await TestApp.settle(tester);

    final List<SavedQr> saved = (await tester.runAsync(() => LocalSavedQrRepository(app.db).all()))!;

    expect(PaymentQrReader.read(saved.single.payload).accountNumber, '0123456789');
    expect(saved.single.payeeName, 'CHU NHA');
    expect(saved.single.name, 'CHU NHA');
    // Editing the new bill is the app bar's action.
    expect(find.bySemanticsLabel('Sửa'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('fixed bills list starts empty with a way to add one', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.fixedBills);
    expect(find.textContaining('Lưu mã QR tiền nhà'), findsOneWidget);
    expect(find.text('Thêm hoá đơn cố định'), findsOneWidget);
    await app.close(tester);
  });
}
