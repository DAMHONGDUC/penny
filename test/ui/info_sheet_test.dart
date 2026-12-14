import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_info_sheet.dart';

import '../helpers/test_app.dart';

const String _categoriesHint = 'Chạm để sửa. Bấm Sửa hoặc giữ một danh mục để ẩn và đổi thứ tự. Thay đổi áp dụng từ tháng này.';
const String _categoriesEditHint = 'Kéo để đổi thứ tự. Nút trừ ẩn danh mục, nút cộng hiện lại.';
const String _walletsHint = 'Bấm Sửa hoặc giữ một nguồn để đổi thứ tự xuất hiện.';
const String _applePayLimits = 'Cần iOS 17 trở lên. Chỉ chạy khi chạm thẻ Apple Pay ở quầy thanh toán.';

/// Edit mode wiggles forever, so frames are pumped for a fixed time instead of settled.
Future<void> _pumpFor(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Taps the screen's one info icon and returns once its sheet is up.
Future<void> _openInfo(WidgetTester tester, {bool settle = true}) async {
  await tester.tap(find.byTooltip('Xem giải thích').hitTestable());
  settle ? await TestApp.settle(tester) : await _pumpFor(tester);
  expect(find.byType(AppExplainSheet), findsOneWidget);
}

Future<void> _closeInfo(WidgetTester tester, {bool settle = true}) async {
  await tester.tap(find.byTooltip('Đóng').hitTestable());
  settle ? await TestApp.settle(tester) : await _pumpFor(tester);
  expect(find.byType(AppExplainSheet), findsNothing);
}

void main() {
  testWidgets('Danh mục: the how-to is behind the info icon, and in edit mode it explains edit mode', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    expect(find.text(_categoriesHint), findsNothing);

    await _openInfo(tester);
    expect(find.text(_categoriesHint), findsOneWidget);
    await _closeInfo(tester);

    await tester.tap(find.text('Sửa'));
    await _pumpFor(tester);
    expect(find.text(_categoriesEditHint), findsNothing);
    await _openInfo(tester, settle: false);
    expect(find.text(_categoriesEditHint), findsOneWidget);
    await _closeInfo(tester, settle: false);

    await tester.tap(find.text('Xong'));
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('Nguồn tiền: the order, hidden and credit-card notes are behind the info icon beside the section title', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.wallets);
    expect(find.textContaining(_walletsHint), findsNothing);

    await _openInfo(tester);
    expect(find.textContaining(_walletsHint), findsOneWidget);
    expect(find.textContaining('Thêm thẻ tín dụng để theo dõi dư nợ'), findsOneWidget);
    await _closeInfo(tester);
    await app.close(tester);
  });

  testWidgets('Apple Pay: its limits are behind the info icon beside "Cài thủ công"', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.applePay);
    expect(find.text(_applePayLimits), findsNothing);

    await _openInfo(tester);
    expect(find.text(_applePayLimits), findsOneWidget);
    await _closeInfo(tester);
    await app.close(tester);
  });
}
