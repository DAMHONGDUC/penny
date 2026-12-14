import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the source sheet switches between Tài khoản and the credit lines and leaves hidden sources out', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => (app.db.update(app.db.wallets)..where(($WalletsTable w) => w.id.equals('vietinbank'))).write(const WalletsCompanion(hidden: Value<bool>(true))));
    await app.open(tester, AppRoutes.add);
    await tester.tap(find.text('Tiền mặt').hitTestable());
    await TestApp.settle(tester);
    // Cash is in use, so the sheet opens on Tài khoản: cash, the e-wallets and the banks together.
    expect(find.text('Đổi nguồn tiền'), findsOneWidget);
    expect(find.text('MoMo').hitTestable(), findsOneWidget);
    expect(find.text('Vietcombank').hitTestable(), findsOneWidget);
    expect(find.text('VietinBank Credit').hitTestable(), findsNothing);
    // A bank the user hid is left out.
    expect(find.text('VietinBank'), findsNothing);

    await tester.tap(find.text('Tín dụng').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('Vietcombank').hitTestable(), findsNothing);
    await tester.tap(find.text('VietinBank Credit').hitTestable());
    await TestApp.settle(tester);

    expect(find.text('Đổi nguồn tiền'), findsNothing);
    expect(find.text('VietinBank Credit'), findsOneWidget);
    await app.close(tester);
  });
}
