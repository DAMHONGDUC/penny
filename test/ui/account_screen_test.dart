import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:penny/features/account/domain/account_gateway.dart';
import 'package:penny/features/account/presentation/account_screen.dart';
import 'package:penny/features/account/providers.dart';
import 'package:penny/features/sync/domain/sync_state.dart';
import 'package:penny/features/sync/providers.dart';

import '../helpers/test_app.dart';

const String _row = 'Đã đăng nhập';
const String _email = 'an@example.com';

final class _Account implements AccountGateway {
  final StreamController<String?> _uids = StreamController<String?>.broadcast();

  @override
  String? uid = 'u1';

  void leave() {
    uid = null;
    _uids.add(null);
  }

  @override
  Stream<String?> watchUid() async* {
    yield uid;
    yield* _uids.stream;
  }

  @override
  AccountProvider? get provider => uid == null ? null : AccountProvider.google;

  @override
  String? get email => uid == null ? null : _email;

  @override
  Future<String?> signIn(AccountProvider provider) async => uid;

  @override
  Future<void> signOut() async => leave();

  @override
  Future<bool> deleteAccount() async => true;
}

final class _Sync extends SyncController {
  _Sync(this.account);

  final _Account account;
  final List<String> asked = <String>[];
  SyncOutcome outcome = SyncOutcome.synced;
  bool deletes = true;

  @override
  SyncState build() => const SyncState(status: SyncStatus.idle);

  void show(SyncStatus status) => state = SyncState(status: status);

  @override
  Future<SyncOutcome> syncNow(String reason) async {
    asked.add('sync');
    if (outcome == SyncOutcome.needsSignIn) account.leave();

    return outcome;
  }

  @override
  Future<void> signOut() async {
    asked.add('signOut');
    account.leave();
  }

  @override
  Future<bool> deleteAccount() async {
    asked.add('delete');
    if (deletes) account.leave();

    return deletes;
  }
}

void main() {
  late _Account account;
  late _Sync sync;

  Future<TestApp> open(WidgetTester tester) async {
    account = _Account();
    sync = _Sync(account);
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[accountGatewayProvider.overrideWithValue(account), syncProvider.overrideWith(() => sync)]);

    app.container(tester).read(routerProvider).go(AppRoutes.settings);
    await TestApp.settle(tester);

    return app;
  }

  Future<void> openAccount(WidgetTester tester) async {
    await tester.tap(find.text(_row).hitTestable());
    await TestApp.settle(tester);
    expect(find.byType(AccountScreen), findsOneWidget);
  }

  testWidgets('signed in, Settings has one row for the account and its actions are on its own screen', (WidgetTester tester) async {
    final TestApp app = await open(tester);

    expect(find.text(_row), findsOneWidget);
    expect(find.text('Đồng bộ ngay'), findsNothing);
    expect(find.text('Đăng xuất'), findsNothing);
    expect(find.text('Xoá tài khoản'), findsNothing);

    await openAccount(tester);
    expect(find.text(_email), findsOneWidget);
    await tester.tap(find.text('Đồng bộ ngay'));
    await tester.pump();
    expect(sync.asked, <String>['sync']);
    expect(find.text('Đã đồng bộ'), findsOneWidget);
    expect(find.byType(AccountScreen), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('signing out asks, then goes back to Settings with the way to sign in', (WidgetTester tester) async {
    final TestApp app = await open(tester);

    await openAccount(tester);
    await tester.tap(find.text('Đăng xuất'));
    await TestApp.settle(tester);
    expect(sync.asked, isEmpty);
    await tester.tap(find.text('Đăng xuất').last);
    await TestApp.settle(tester);
    expect(sync.asked, <String>['signOut']);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.text('Đăng nhập').hitTestable(), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the bin asks before deleting; closed half way it stays, deleted it goes back', (WidgetTester tester) async {
    final TestApp app = await open(tester);

    await openAccount(tester);
    sync.deletes = false;
    await tester.tap(find.bySemanticsLabel('Xoá tài khoản'));
    await TestApp.settle(tester);
    expect(sync.asked, isEmpty);
    await tester.tap(find.text('Xoá vĩnh viễn'));
    await TestApp.settle(tester);
    expect(find.byType(AccountScreen), findsOneWidget);

    sync.deletes = true;
    await tester.tap(find.bySemanticsLabel('Xoá tài khoản'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Xoá vĩnh viễn'));
    await TestApp.settle(tester);
    expect(sync.asked, <String>['delete', 'delete']);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.text('Đã xoá tài khoản'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a sync that finds the device key gone goes back, signed out', (WidgetTester tester) async {
    final TestApp app = await open(tester);

    await openAccount(tester);
    sync.outcome = SyncOutcome.needsSignIn;
    await tester.tap(find.text('Đồng bộ ngay'));
    await TestApp.settle(tester);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.text('Khoá trên máy này không còn dùng được. Hãy đăng nhập lại để đồng bộ.'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a sync that goes on after leaving the account screen shows on its row in Settings, then stops', (WidgetTester tester) async {
    final TestApp app = await open(tester);

    await openAccount(tester);
    sync.show(SyncStatus.running);
    await tester.pump();
    expect(find.byType(AppLoading), findsOneWidget);

    // The ring never settles, so time moves by hand.
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.text('Đang đồng bộ…'), findsOneWidget);
    expect(find.byType(AppLoading), findsOneWidget);

    sync.show(SyncStatus.failed);
    await TestApp.settle(tester);
    expect(find.byType(AppLoading), findsNothing);
    expect(find.text('Lần đồng bộ trước chưa xong, Penny sẽ thử lại'), findsOneWidget);
    await app.close(tester);
  });
}
