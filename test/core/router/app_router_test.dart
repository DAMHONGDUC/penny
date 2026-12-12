import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/storage_mode/domain/storage_mode.dart';

void main() {
  test('first launch goes to the storage choice from anywhere', () {
    expect(AppRouter.redirect(location: AppRoutes.home, mode: null, locked: false), AppRoutes.storage);
    expect(AppRouter.redirect(location: AppRoutes.storage, mode: null, locked: false), isNull);
  });

  test('the welcome pages come first, once', () {
    expect(AppRouter.redirect(location: AppRoutes.home, mode: null, locked: false, onboarded: false), AppRoutes.welcome);
    expect(AppRouter.redirect(location: AppRoutes.welcome, mode: null, locked: false, onboarded: false), isNull);
    expect(AppRouter.redirect(location: AppRoutes.welcome, mode: null, locked: false), AppRoutes.storage);
  });

  test('a locked app stays on the lock screen', () {
    expect(AppRouter.redirect(location: AppRoutes.settings, mode: StorageMode.local, locked: true), AppRoutes.lock);
    expect(AppRouter.redirect(location: AppRoutes.lock, mode: StorageMode.local, locked: true), isNull);
  });

  test('past both gates the gate screens send home and the rest stay', () {
    expect(AppRouter.redirect(location: AppRoutes.lock, mode: StorageMode.local, locked: false), AppRoutes.home);
    expect(AppRouter.redirect(location: AppRoutes.storage, mode: StorageMode.local, locked: false), AppRoutes.home);
    expect(AppRouter.redirect(location: AppRoutes.add, mode: StorageMode.local, locked: false), isNull);
  });

  test('a link opened while locked waits behind the lock and opens after it', () {
    const String link = '/add?amount=%E2%82%AB314.000&note=Si%C3%AAu+th%E1%BB%8B';
    final String? toLock = AppRouter.redirect(location: AppRoutes.add, target: link, mode: StorageMode.local, locked: true);

    expect(Uri.parse(toLock!).queryParameters[AppRoutes.nextParam], link);
    expect(AppRouter.redirect(location: AppRoutes.lock, next: link, mode: StorageMode.local, locked: false), link);
  });

  test('after the lock only an in-app path is followed', () {
    expect(AppRouter.redirect(location: AppRoutes.lock, next: '//evil.example', mode: StorageMode.local, locked: false), AppRoutes.home);
    expect(AppRouter.redirect(location: AppRoutes.lock, next: 'https://evil.example', mode: StorageMode.local, locked: false), AppRoutes.home);
  });
}
