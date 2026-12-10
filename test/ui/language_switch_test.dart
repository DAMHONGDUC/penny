import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/constants/preference_keys.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('switching to English relabels the app and is remembered; back to Vietnamese', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await tester.tap(find.bySemanticsLabel('Cài đặt'));
    await TestApp.settle(tester);
    await TestApp.scrollTo(tester, find.text('Ngôn ngữ'));
    expect(find.text('Ngôn ngữ'), findsOneWidget);

    // The row opens a sheet of languages.
    await tester.tap(find.text('Ngôn ngữ'));
    await TestApp.settle(tester);
    await tester.tap(find.text('English'));
    await TestApp.settle(tester);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(app.preferences.getString(PreferenceKeys.language), 'en');

    await tester.tap(find.text('Language'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Tiếng Việt'));
    await TestApp.settle(tester);
    expect(find.text('Ngôn ngữ'), findsOneWidget);
    await app.close(tester);
  });
}
