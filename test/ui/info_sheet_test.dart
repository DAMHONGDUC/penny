import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_info_sheet.dart';

import '../helpers/test_app.dart';

const String _categoriesHint =
    'Chạm để sửa, ẩn hoặc chuyển giữa Chính và Phụ. Nhấn giữ một danh mục rồi kéo để đổi thứ tự. Thay đổi áp dụng từ tháng này.';
const String _walletsHint = 'Nhấn giữ một nguồn rồi kéo để đổi thứ tự xuất hiện.';
const String _applePayLimits = 'Cần iOS 17 trở lên. Chỉ chạy khi chạm thẻ Apple Pay ở quầy thanh toán. '
    'iOS không cho app nào tự cài tự động hoá, nên bạn cần tạo một lần theo các bước.';

/// Taps the screen's one info icon, [inHeader] a round button there, and returns once its sheet is up.
Future<void> _openInfo(WidgetTester tester, {bool inHeader = false}) async {
  await tester.tap(inHeader ? find.bySemanticsLabel('Xem giải thích') : find.byTooltip('Xem giải thích').hitTestable());
  await TestApp.settle(tester);
  expect(find.byType(AppExplainSheet), findsOneWidget);
}

Future<void> _closeInfo(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Đóng').hitTestable());
  await TestApp.settle(tester);
  expect(find.byType(AppExplainSheet), findsNothing);
}

void main() {
  testWidgets('Danh mục: the how-to is behind the info icon', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.categories);
    expect(find.text(_categoriesHint), findsNothing);

    await _openInfo(tester, inHeader: true);
    expect(find.text(_categoriesHint), findsOneWidget);
    await _closeInfo(tester);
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

  testWidgets('Apple Pay: its limits are behind the info icon beside "Các bước"', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.applePay);
    expect(find.text(_applePayLimits), findsNothing);

    await _openInfo(tester);
    expect(find.text(_applePayLimits), findsOneWidget);
    await _closeInfo(tester);
    await app.close(tester);
  });
}
