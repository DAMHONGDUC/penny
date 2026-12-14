import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/router/app_routes.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the source sheet switches between Ví, the banks and the credit lines and leaves hidden banks out', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.runAsync(() => (app.db.update(app.db.wallets)..where(($WalletsTable w) => w.id.equals('mbbank'))).write(const WalletsCompanion(hidden: Value<bool>(true))));
    await app.open(tester, AppRoutes.add);
    await tester.tap(find.text('Tiền mặt').hitTestable());
    await TestApp.settle(tester);
    // Cash is in use, so the sheet opens on Ví.
    expect(find.text('Đổi nguồn tiền'), findsOneWidget);
    expect(find.text('MoMo').hitTestable(), findsOneWidget);
    expect(find.text('Vietcombank').hitTestable(), findsNothing);

    await tester.tap(find.text('Ngân hàng').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('Vietcombank').hitTestable(), findsOneWidget);
    expect(find.text('BIDV Credit').hitTestable(), findsNothing);
    // Every bank starts shown; one the user hid is left out.
    expect(find.text('ACB').hitTestable(), findsOneWidget);
    expect(find.text('MB Bank'), findsNothing);

    await tester.tap(find.text('Tín dụng').hitTestable());
    await TestApp.settle(tester);
    expect(find.text('Vietcombank').hitTestable(), findsNothing);
    await tester.tap(find.text('BIDV Credit').hitTestable());
    await TestApp.settle(tester);

    expect(find.text('Đổi nguồn tiền'), findsNothing);
    expect(find.text('BIDV Credit'), findsOneWidget);
    await app.close(tester);
  });
}
