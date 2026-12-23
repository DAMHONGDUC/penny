import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';

void main() {
  test('the welcome pages come first, once', () {
    expect(AppRouter.redirect(location: AppRoutes.home, locked: false, onboarded: false), AppRoutes.welcome);
    expect(AppRouter.redirect(location: AppRoutes.welcome, locked: false, onboarded: false), isNull);
    expect(AppRouter.redirect(location: AppRoutes.welcome, locked: false), AppRoutes.home);
  });

  test('a locked app stays on the lock screen', () {
    expect(AppRouter.redirect(location: AppRoutes.settings, locked: true), AppRoutes.lock);
    expect(AppRouter.redirect(location: AppRoutes.lock, locked: true), isNull);
  });

  test('past the gates the gate screens send home and the rest stay', () {
    expect(AppRouter.redirect(location: AppRoutes.lock, locked: false), AppRoutes.home);
    expect(AppRouter.redirect(location: AppRoutes.add, locked: false), isNull);
  });

  test('a link opened while locked waits behind the lock and opens after it', () {
    const String link = '/add?amount=%E2%82%AB314.000&note=Si%C3%AAu+th%E1%BB%8B';
    final String? toLock = AppRouter.redirect(location: AppRoutes.add, target: link, locked: true);

    expect(Uri.parse(toLock!).queryParameters[AppRoutes.nextParam], link);
    expect(AppRouter.redirect(location: AppRoutes.lock, next: link, locked: false), link);
  });

  test('after the lock only an in-app path is followed', () {
    expect(AppRouter.redirect(location: AppRoutes.lock, next: '//evil.example', locked: false), AppRoutes.home);
    expect(AppRouter.redirect(location: AppRoutes.lock, next: 'https://evil.example', locked: false), AppRoutes.home);
  });

  test('a widget link is kept through the lock as its in-app path', () {
    expect(AppRouter.inApp(Uri.parse('penny://app/scan')), '/scan');
    expect(AppRouter.inApp(Uri.parse('penny://app/transaction?id=t0')), '/transaction?id=t0');
  });
}
