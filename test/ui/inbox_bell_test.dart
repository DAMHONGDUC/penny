import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/features/notifications/data/local_inbox_repository.dart';
import 'package:penny/features/notifications/domain/inbox_entry.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the bell counts unread notices; tapping one marks it read and opens its screen', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final LocalInboxRepository inbox = LocalInboxRepository(app.db);
    final DateTime now = DateTime.now();

    // One write per real-async gap, then a settle, as the other screen tests do.
    await tester.runAsync(
      () => inbox.add(InboxEntry(id: 'a', title: 'Penny', body: 'Chờ bạn xác nhận: Cà phê', payload: 'pending:t1', fireAt: now.subtract(const Duration(minutes: 5)), amount: 45000)),
    );
    await TestApp.settle(tester);
    await tester.runAsync(
      () => inbox.add(
        InboxEntry(id: 'b', title: 'Penny', body: 'Đã nhận: Lương', payload: 'budget', fireAt: now.subtract(const Duration(minutes: 1)), amount: 9000000, flow: NoticeFlow.income),
      ),
    );
    await TestApp.settle(tester);

    expect(find.bySemanticsLabel('Thông báo, 2 chưa đọc'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Thông báo, 2 chưa đọc'));
    await TestApp.settle(tester);
    // The transaction's name leads; what happened to it sits under it with the time.
    expect(find.text('Cà phê'), findsOneWidget);
    expect(find.textContaining('Chờ bạn xác nhận · '), findsOneWidget);
    expect(find.text('Đã nhận: Lương'), findsOneWidget);
    expect(find.textContaining('Ngân sách ngày · '), findsOneWidget);
    expect(find.text('2 chưa đọc'), findsOneWidget);
    expect(find.text('−45.000đ'), findsOneWidget);
    expect(find.text('+9.000.000đ'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);

    await tester.tap(find.text('Cà phê'));
    await TestApp.settle(tester);
    expect(find.text('Cần xác nhận'), findsOneWidget);

    // Back on Home, one is left unread.
    await tester.tap(find.bySemanticsLabel('Quay lại').first);
    await TestApp.settle(tester);
    await tester.tap(find.bySemanticsLabel('Quay lại').first);
    await TestApp.settle(tester);
    expect(find.bySemanticsLabel('Thông báo, 1 chưa đọc'), findsOneWidget);
    await app.close(tester);
  });
}
