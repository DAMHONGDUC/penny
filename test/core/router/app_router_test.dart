import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/storage_mode/domain/storage_mode.dart';

void main() {
  test('first launch goes to the storage choice from anywhere', () {
    expect(AppRouter.redirect(location: AppRoutes.home, mode: null, locked: false), AppRoutes.storage);
    expect(AppRouter.redirect(location: AppRoutes.storage, mode: null, locked: false), isNull);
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
}
