import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, Scaffold;
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/qr/presentation/bank_handoff_sheet.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('before the bank opens, the sheet says how to pick the saved code; only its button goes on', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.settings);
    final BuildContext context = tester.element(find.byType(Scaffold).last);
    Future<bool> opened = BankHandoffSheet.show(context, bank: 'Vietcombank', carriesAmount: true);

    await TestApp.settle(tester);
    expect(find.text('Chọn ảnh mới nhất. Người nhận, số tiền và nội dung sẽ tự điền.'), findsOneWidget);
    await tester.tap(find.text('Mở Vietcombank'));
    await TestApp.settle(tester);
    expect(await opened, isTrue);

    opened = BankHandoffSheet.show(context, bank: 'Vietcombank', carriesAmount: false);
    await TestApp.settle(tester);
    expect(find.text('Chọn ảnh mới nhất, rồi dán số tiền đã chép.'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    await TestApp.settle(tester);
    expect(await opened, isFalse);
    await app.close(tester);
  });
}
