import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_controls.dart';

import '../helpers/test_app.dart';

void main() {
  Finder switchOf(String label) => find.descendant(of: find.widgetWithText(AppRow, label), matching: find.byType(AppSwitch));

  testWidgets('the three nudges are on from the start; each one, then all, can be turned off', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    Iterable<int> scheduled() => app.notifications.scheduled.keys.where((int id) => id >= NoticeIds.logFirst);

    expect(scheduled(), hasLength(3));
    await app.open(tester, AppRoutes.logReminder);
    for (final String time in <String>['08:30', '12:30', '19:00']) {
      expect(find.text(time), findsOneWidget);
    }

    await tester.tap(switchOf('Buổi trưa'));
    await TestApp.settle(tester);
    expect(scheduled(), <int>[NoticeIds.logFirst, NoticeIds.logFirst + 2]);
    expect(app.preferences.getBool(PreferenceKeys.logSlotOn('noon')), isFalse);

    await tester.tap(switchOf('Nhắc mỗi ngày'));
    await TestApp.settle(tester);
    expect(scheduled(), isEmpty);
    await app.close(tester);
  });

  testWidgets('a tap on a part of the day opens its time picker', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await app.open(tester, AppRoutes.logReminder);
    await tester.tap(find.text('Chiều tối'));
    await TestApp.settle(tester);
    expect(find.text('Chiều tối'), findsNWidgets(2));
    await app.close(tester);
  });
}
