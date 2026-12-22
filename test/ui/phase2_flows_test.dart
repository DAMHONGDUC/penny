import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/payment_methods/presentation/wallet_mark.dart';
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
    // The amounts sit on their own line under "Hôm nay", above the line that says what is left.
    final double title = tester.getTopLeft(find.text('Hôm nay')).dy;
    final double amounts = tester.getTopLeft(find.textContaining('/ 300.000', findRichText: true)).dy;
    expect(amounts, greaterThan(title));
    expect(amounts, lessThan(tester.getTopLeft(find.textContaining('còn 300.000 đ')).dy));
    await app.close(tester);
  });

  testWidgets('daily budget: a typed amount saves without a Return key', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.tap(find.text('Đặt ngân sách ngày'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Số tiền mỗi ngày'));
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
    expect(find.text('Thu chi cố định'), findsWidgets);
    expect(find.textContaining('Lưu tiền nhà'), findsOneWidget);
    expect(find.bySemanticsLabel('Thêm khoản chi cố định'), findsOneWidget);
    // The Thu tab lists the incomes, with its own way to add one.
    await tester.tap(find.text('Thu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lưu lương'), findsOneWidget);
    expect(find.bySemanticsLabel('Thêm khoản thu cố định'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a new fixed bill has the detail\'s cards and no QR, its day picked in a sheet', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.fixedBill);
    expect(find.text('Chưa có mã QR'), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, 'Ví dụ: Tiền nhà'), 'Internet');
    await tester.pumpAndSettle();
    // The due row opens a wheel sheet: the wheel moves to 3 and Lưu keeps it.
    await TestApp.scrollTo(tester, find.text('Hạn'));
    await tester.tap(find.text('Hạn'));
    await tester.pumpAndSettle();
    final ListWheelScrollView wheel = tester.widget<ListWheelScrollView>(find.byType(ListWheelScrollView));
    (wheel.controller! as FixedExtentScrollController).jumpToItem(2);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu').last);
    await tester.pumpAndSettle();
    expect(find.text('Ngày 3 mỗi tháng'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu'));
    await TestApp.settle(tester);

    final List<SavedQr> saved = (await tester.runAsync(() => LocalSavedQrRepository(app.db).all()))!;
    expect(saved.single.name, 'Internet');
    expect(saved.single.payload, isEmpty);
    expect(saved.single.dueDay, 3);
    await app.close(tester);
  });

  testWidgets('a fixed income shows under Thu only and opens its detail', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, AppRoutes.fixedBills);
    expect(find.text('Lương công ty'), findsNothing);
    await tester.tap(find.text('Thu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lương công ty'));
    await tester.pumpAndSettle();
    // Three cards: what it is, the amount, the details; then one action, no bank app.
    expect(find.text('Lương công ty'), findsOneWidget);
    expect(find.text('Nhận vào'), findsOneWidget);
    expect(find.text('Ngày 10 mỗi tháng'), findsOneWidget);
    expect(find.text('Đã thu'), findsOneWidget);
    expect(find.text('Đã chi'), findsNothing);
    await app.close(tester);
  });

  testWidgets('Đã thu records an income and closes the period', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    await tester.tap(find.text('Đã thu'));
    await TestApp.settle(tester);

    final DateTime now = DateTime.now();
    final List<TransactionRecord> month = (await tester.runAsync(() => LocalTransactionRepository(app.db).watchMonth('${now.year}-${now.month.toString().padLeft(2, '0')}').first))!;
    final TransactionRecord record = month.single;
    expect(record.isIncome, isTrue);
    expect(record.amount, 25000000);
    expect(record.savedQrId, 's1');
    final SavedQr? bill = await tester.runAsync<SavedQr?>(() => LocalSavedQrRepository(app.db).get('s1'));
    expect(bill!.lastPaidPeriod, isNotNull);
    await app.close(tester);
  });

  testWidgets('Hoàn tác takes back the period: its transaction goes and the item is unreceived again', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final DateTime now = DateTime.now();
    final String month = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary().paidFor(month, amount: 25000000)));
    await tester.runAsync(
      () => LocalTransactionRepository(app.db).add(
        TransactionDraft(
          kind: CategoryKind.income,
          amount: 25000000,
          categoryId: 'salary',
          categoryName: 'Lương',
          categoryIcon: 'salary',
          categoryRole: CategoryRole.spending,
          walletId: 'cash',
          note: '',
          occurredAt: now,
          savedQrId: 's1',
        ),
      ),
    );
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    // Both actions while the period is paid: undo beside "received".
    expect(find.text('Đã thu'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await TestApp.settle(tester);

    final List<TransactionRecord> left = (await tester.runAsync(() => LocalTransactionRepository(app.db).watchMonth(month).first))!;
    final SavedQr? bill = await tester.runAsync<SavedQr?>(() => LocalSavedQrRepository(app.db).get('s1'));
    expect(left, isEmpty);
    expect(bill!.lastPaidPeriod, isNull);
    expect(bill.useCount, 0);
    // Nothing left to take back, so the undo goes; the screen stays open.
    expect(find.text('Hoàn tác'), findsNothing);
    expect(find.text('Đã thu'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a fixed income saved from the form keeps its kind and no code', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, '${AppRoutes.fixedBill}?${AppRoutes.kindParam}=income');
    expect(find.text('Thêm khoản thu cố định'), findsOneWidget);
    expect(find.text('Chưa có mã QR'), findsNothing);
    expect(find.text('Nhận vào'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Ví dụ: Tiền nhà'), 'Lương');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Lưu'));
    await TestApp.settle(tester);

    final List<SavedQr> saved = (await tester.runAsync(() => LocalSavedQrRepository(app.db).all()))!;
    expect(saved.single.kind, CategoryKind.income);
    expect(saved.single.payload, isEmpty);
    expect(saved.single.categoryId, 'salary');
    await app.close(tester);
  });

  testWidgets('a fixed item row shows its source and due date', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, AppRoutes.fixedBills);
    await tester.tap(find.text('Thu'));
    await tester.pumpAndSettle();
    // A row names its source by its mark alone, the due date beside it.
    expect(find.byWidgetPredicate((Widget w) => w is WalletMark && w.walletId == 'cash'), findsOneWidget);
    // The due date itself, not the status pill (which reads "Quá hạn" once the day has passed).
    expect(find.textContaining(RegExp(r'^Hạn \d\d/\d\d$')), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the source is picked in a sheet and saved at once', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    await tester.tap(find.text('Nhận vào'));
    await TestApp.settle(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Vietcombank')));
    await TestApp.settle(tester);

    final SavedQr? bill = await tester.runAsync<SavedQr?>(() => LocalSavedQrRepository(app.db).get('s1'));
    expect(bill!.walletId, 'vcb');
    // An income has no payee card.
    expect(find.text('NGƯỜI NHẬN'), findsNothing);
    await app.close(tester);
  });

  testWidgets('a fixed expense detail shows no payee, only its own fields', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary().copyWith(kind: CategoryKind.expense, categoryId: 'bills', payload: QrCodes.bankTransfer(bankBin: '970436', accountNumber: '0123456789', payeeName: 'CHU NHA'))));
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    expect(find.text('0123456789'), findsNothing);
    expect(find.text('Quét lại'), findsNothing);
    expect(find.text('Đã chi'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the name, description and amount card carry a pencil, and the description is saved when left', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    // The per-period amount in the info card is shown only; the amount card is where it is typed.
    expect(find.byIcon(AppIcons.edit), findsNWidgets(3));
    await tester.enterText(find.widgetWithText(TextField, 'Mô tả (không bắt buộc)'), 'Công ty A');
    FocusManager.instance.primaryFocus?.unfocus();
    await TestApp.settle(tester);

    final SavedQr? bill = await tester.runAsync<SavedQr?>(() => LocalSavedQrRepository(app.db).get('s1'));
    expect(bill!.description, 'Công ty A');
    await app.close(tester);
  });

  testWidgets('the amount typed on the amount card is the saved per-period amount', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    await tester.enterText(find.byType(EditableText).first, '30000000');
    await tester.pump(const Duration(seconds: 1));
    await TestApp.settle(tester);

    final SavedQr? bill = await tester.runAsync<SavedQr?>(() => LocalSavedQrRepository(app.db).get('s1'));
    expect(bill!.amount, 30000000);
    await app.close(tester);
  });

  testWidgets('the category is picked in place, in its own card', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => LocalSavedQrRepository(app.db).save(salary()));
    await app.open(tester, '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=s1');
    await TestApp.scrollTo(tester, find.text('Freelancer'));
    await tester.tap(find.text('Freelancer'));
    await TestApp.settle(tester);

    final SavedQr? bill = await tester.runAsync<SavedQr?>(() => LocalSavedQrRepository(app.db).get('s1'));
    expect(bill!.categoryId, 'freelance');
    await app.close(tester);
  });
}


SavedQr salary() => SavedQr(
      id: 's1',
      kind: CategoryKind.income,
      name: 'Lương công ty',
      iconKey: 'salary',
      payload: '',
      payeeName: '',
      amountMode: AmountMode.fixed,
      amount: 25000000,
      categoryId: 'salary',
      walletId: 'cash',
      repeat: BillRepeat.monthly,
      dueDay: 10,
      createdAt: DateTime(2026),
    );
