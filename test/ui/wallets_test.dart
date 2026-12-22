import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_floating_button.dart';
import 'package:penny/core/widgets/app_controls.dart';
import 'package:penny/features/transactions/presentation/widgets/wallet_picker.dart';
import 'package:penny/features/wallets/data/local_wallet_repository.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a credit card added from Nguồn tiền shows with what it owes, and its page lets it be updated', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    await tester.tap(find.byType(AppFloatingButton).hitTestable());
    await TestApp.settle(tester);

    await tester.tap(find.text('Thẻ tín dụng'));
    await TestApp.settle(tester);
    // The debt comes first on the form, the name under it.
    await tester.enterText(find.byType(EditableText).first, '3200000');
    await tester.enterText(find.byType(EditableText).last, 'Visa Techcombank');
    await TestApp.settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Lưu').hitTestable());
    await TestApp.settle(tester);

    // The new card joins the credit lines, at the bottom of the credit tab.
    await tester.tap(find.text('Tín dụng').first);
    await TestApp.settle(tester);
    await TestApp.scrollTo(tester, find.text('Visa Techcombank'));
    expect(find.text('Visa Techcombank'), findsOneWidget);
    expect(find.textContaining('3.200.000'), findsOneWidget);

    await tester.tap(find.text('Visa Techcombank'));
    await TestApp.settle(tester);
    expect(find.text('Dư nợ hiện tại'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Trả thẻ'), findsNothing);
    await app.close(tester);
  });

  testWidgets('every source starts shown; a hidden bank is shown again from its eye on Nguồn tiền', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    expect(find.text('Đang ẩn'), findsNothing);
    await tester.runAsync(() => (app.db.update(app.db.wallets)..where(($WalletsTable w) => w.id.equals('vietinbank'))).write(const WalletsCompanion(hidden: Value<bool>(true))));
    await TestApp.settle(tester);
    // The hidden card sits under every shown bank.
    await TestApp.scrollTo(tester, find.text('Đang ẩn'));
    await TestApp.scrollTo(tester, find.text('VietinBank'));
    await tester.tap(find.byTooltip('Hiện nguồn này').first);
    await TestApp.settle(tester);

    final WalletRow mb = (await tester.runAsync(() => (app.db.select(app.db.wallets)..where(($WalletsTable w) => w.id.equals('vietinbank'))).getSingle()))!;
    expect(mb.hidden, isFalse);
    await app.close(tester);
  });

  testWidgets('a source made Mặc định on its page is tagged on Nguồn tiền and picked first when recording', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, '${AppRoutes.wallet}?${AppRoutes.idParam}=vietinbank');
    // The pickers switch is labelled by its state, short: Hiện while shown.
    expect(find.text('Hiện'), findsOneWidget);
    await tester.tap(find.descendant(of: find.widgetWithText(AppRow, 'Mặc định'), matching: find.byType(AppSwitch)));
    await TestApp.settle(tester);
    expect(app.preferences.getString('default_wallet'), 'vietinbank');

    await app.open(tester, AppRoutes.wallets);
    await TestApp.scrollTo(tester, find.text('VietinBank'));
    expect(find.text('Mặc định'), findsOneWidget);

    await app.open(tester, AppRoutes.add);
    expect(tester.widget<WalletPicker>(find.byType(WalletPicker)).selectedId, 'vietinbank');

    // Hiding it leaves the pickers, so it stops being the default; the switch then reads Ẩn.
    await app.open(tester, '${AppRoutes.wallet}?${AppRoutes.idParam}=vietinbank');
    await tester.tap(find.descendant(of: find.widgetWithText(AppRow, 'Hiện'), matching: find.byType(AppSwitch)));
    await TestApp.settle(tester);
    expect(find.text('Ẩn'), findsOneWidget);
    expect(app.preferences.getString('default_wallet'), isNull);
    await app.close(tester);
  });


  testWidgets('a new fixed item starts on the last picked source', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: <String, Object>{PreferenceKeys.lastWallet: 'vcb'});

    await app.open(tester, AppRoutes.fixedBill);
    expect(find.text('Vietcombank'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a new fixed item never starts on a source hidden since it was last picked', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, preferences: <String, Object>{PreferenceKeys.lastWallet: 'vcb'});

    await tester.runAsync(() => LocalWalletRepository(app.db).setHidden('vcb', hidden: true));
    await app.open(tester, AppRoutes.fixedBill);
    expect(find.text('Vietcombank'), findsNothing);
    expect(find.text('Tiền mặt'), findsOneWidget);
    await app.close(tester);
  });
}
