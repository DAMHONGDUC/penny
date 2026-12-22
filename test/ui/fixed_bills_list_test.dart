import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_bottom_actions.dart';
import 'package:penny/core/widgets/app_floating_button.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/fixed_bills/presentation/fixed_bill_detail_screen.dart';

import '../helpers/test_app.dart';

SavedQr _bill(String id, int useCount) => SavedQr(
  id: id,
  kind: CategoryKind.expense,
  name: id,
  iconKey: 'housing',
  payload: '',
  payeeName: '',
  amountMode: AmountMode.fixed,
  amount: 4500000,
  categoryId: 'housing',
  walletId: 'vcb',
  repeat: BillRepeat.monthly,
  dueDay: 5,
  useCount: useCount,
  createdAt: DateTime(2026),
);

void main() {
  testWidgets('a held fixed item grows, the others slide as it is dragged, and the order is saved', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final LocalSavedQrRepository bills = LocalSavedQrRepository(app.db);

    for (final (int index, String id) in <String>['Rent', 'Power', 'Water'].indexed) {
      await tester.runAsync(() => bills.save(_bill(id, 9 - index)));
    }
    await app.open(tester, AppRoutes.fixedBills);
    expect(find.text('Sửa'), findsNothing);

    final Offset from = tester.getCenter(find.text('Rent'));
    final Offset to = tester.getCenter(find.text('Water'));
    final double width = tester.getRect(find.text('Rent')).width;
    final double power = tester.getCenter(find.text('Power')).dy;
    final TestGesture gesture = await tester.startGesture(from);

    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getRect(find.text('Rent')).width, greaterThan(width));
    for (int step = 1; step <= 5; step++) {
      await gesture.moveTo(Offset.lerp(from, to, step / 5)!);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getCenter(find.text('Power')).dy, lessThan(power));
    await gesture.up();
    await TestApp.settle(tester);

    final List<SavedQr> saved = (await tester.runAsync(() => bills.watchAll().first))!;
    expect(saved.map((SavedQr b) => b.id), <String>['Power', 'Water', 'Rent']);
    await app.close(tester);
  });

  testWidgets('the floating plus replaces the bottom button and adds an item of the kind on show', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.fixedBills);
    expect(find.byType(AppBottomActions), findsNothing);
    await tester.tap(find.text('Thu').hitTestable());
    await TestApp.settle(tester);
    expect(find.bySemanticsLabel('Thêm khoản thu cố định'), findsOneWidget);

    await tester.tap(find.byType(AppFloatingButton).hitTestable());
    await TestApp.settle(tester);
    expect(find.byType(FixedBillDetailScreen), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('scrolled, the totals go and the kind switch stays pinned on top, still working', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final LocalSavedQrRepository bills = LocalSavedQrRepository(app.db);

    for (int i = 0; i < 15; i++) {
      await tester.runAsync(() => bills.save(_bill('Bill $i', 20 - i)));
    }
    await app.open(tester, AppRoutes.fixedBills);
    final Finder income = find.text('Thu').hitTestable();
    final double before = tester.getCenter(income).dy;

    await tester.drag(find.text('Bill 4'), const Offset(0, -400));
    await TestApp.settle(tester);
    expect(find.text('Tổng mỗi kỳ').hitTestable(), findsNothing);
    final double pinned = tester.getCenter(income).dy;
    expect(pinned, lessThan(before));

    await tester.drag(find.text('Bill 9'), const Offset(0, -150));
    await TestApp.settle(tester);
    expect(tester.getCenter(income).dy, pinned);

    await tester.tap(income);
    await TestApp.settle(tester);
    expect(find.textContaining('Lưu lương').hitTestable(), findsOneWidget);
    await app.close(tester);
  });
}
