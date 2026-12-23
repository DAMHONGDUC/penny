import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/widgets/app_controls.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';

import '../helpers/test_app.dart';

void main() {
  final TargetPlatformVariant ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final TargetPlatformVariant android = TargetPlatformVariant.only(TargetPlatform.android);

  GoRouter router(TestApp app, WidgetTester tester) => app.container(tester).read(routerProvider);

  /// Slow enough between frames that the distance decides, not the fling.
  Future<TestGesture> drag(WidgetTester tester, Offset from, Offset step, {int steps = 15}) async {
    final TestGesture finger = await tester.startGesture(from);
    for (int i = 1; i <= steps; i++) {
      await finger.moveBy(step, timeStamp: Duration(milliseconds: 100 * i));
      await tester.pump(const Duration(milliseconds: 100));
    }

    return finger;
  }

  Future<void> letGo(WidgetTester tester, TestGesture finger) async {
    await finger.up(timeStamp: const Duration(seconds: 5));
    await TestApp.settle(tester);
  }

  for (final (String place, double x) in <(String, double)>[('the edge', 5), ('the middle', 150)]) {
    testWidgets('a swipe right from $place goes back', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester);
      await app.open(tester, AppRoutes.notifications);
      expect(router(app, tester).canPop(), isTrue);

      await letGo(tester, await drag(tester, Offset(x, 500), const Offset(16, 0)));
      expect(router(app, tester).canPop(), isFalse);

      // The gesture is over: the next page opens and swipes away too.
      await app.open(tester, AppRoutes.notifications);
      await letGo(tester, await drag(tester, Offset(x, 500), const Offset(16, 0)));
      expect(router(app, tester).canPop(), isFalse);
      await app.close(tester);
    }, variant: ios);
  }

  testWidgets('a short swipe, a swipe left and a scroll all leave the page open', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.categories);

    await letGo(tester, await drag(tester, const Offset(150, 500), const Offset(16, 0), steps: 5));
    expect(router(app, tester).canPop(), isTrue);
    await letGo(tester, await drag(tester, const Offset(350, 500), const Offset(-16, 0)));
    expect(router(app, tester).canPop(), isTrue);
    await letGo(tester, await drag(tester, const Offset(150, 600), const Offset(4, -16)));
    expect(router(app, tester).canPop(), isTrue);
    await app.close(tester);
  }, variant: ios);

  testWidgets('a drag along the Chi / Thu switch moves the switch, not the page', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.add);
    final Offset chi = tester.getCenter(find.text('Chi'));
    final Offset thu = tester.getCenter(find.text('Thu'));

    await letGo(tester, await drag(tester, chi, (thu - chi) / 15));
    expect(router(app, tester).canPop(), isTrue);
    expect(tester.widget<AppSegmented<CategoryKind>>(find.byType(AppSegmented<CategoryKind>)).selected, CategoryKind.income);
    await app.close(tester);
  }, variant: ios);

  testWidgets('a page closed in the middle of a swipe leaves the navigator free', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.notifications);
    final NavigatorState navigator = router(app, tester).routerDelegate.navigatorKey.currentState!;
    final TestGesture finger = await drag(tester, const Offset(150, 500), const Offset(16, 0), steps: 5);
    expect(navigator.userGestureInProgress, isTrue);

    router(app, tester).go(AppRoutes.home);
    await TestApp.settle(tester);
    await letGo(tester, finger);
    expect(navigator.userGestureInProgress, isFalse);
    await app.close(tester);
  }, variant: ios);

  testWidgets('Android keeps its own back gesture', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.notifications);

    await letGo(tester, await drag(tester, const Offset(150, 500), const Offset(16, 0)));
    expect(router(app, tester).canPop(), isTrue);
    await app.close(tester);
  }, variant: android);
}
