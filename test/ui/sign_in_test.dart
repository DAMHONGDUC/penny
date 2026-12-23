import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/router/app_router.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/widgets/app_presenters.dart';
import 'package:penny/features/account/domain/account_gateway.dart';
import 'package:penny/features/account/presentation/sign_in_screen.dart';
import 'package:penny/features/account/providers.dart';
import 'package:penny/features/sync/domain/sync_state.dart';
import 'package:penny/features/sync/providers.dart';

import '../helpers/test_app.dart';

const String _apple = 'Tiếp tục với Apple';
const String _google = 'Tiếp tục với Google';
const String _running = 'Đang đăng nhập…';

final class _Account implements AccountGateway {
  final StreamController<String?> _uids = StreamController<String?>.broadcast();

  @override
  String? uid;

  void enter(String id) {
    uid = id;
    _uids.add(id);
  }

  @override
  Stream<String?> watchUid() async* {
    yield uid;
    yield* _uids.stream;
  }

  @override
  AccountProvider? get provider => null;

  @override
  String? get email => null;

  @override
  Future<String?> signIn(AccountProvider provider) async => uid;

  @override
  Future<void> signOut() async {}

  @override
  Future<bool> deleteAccount() async => true;
}

/// Answers a sign-in when the test says so.
final class _Sync extends SyncController {
  _Sync(this.account);

  final _Account account;
  final List<AccountProvider> asked = <AccountProvider>[];
  Completer<SyncOutcome> answer = Completer<SyncOutcome>();

  @override
  SyncState build() => const SyncState(status: SyncStatus.idle);

  @override
  Future<SyncOutcome> signIn(AccountProvider provider, String reason) {
    asked.add(provider);

    return answer.future;
  }
}

void main() {
  late _Account account;
  late _Sync sync;

  Future<TestApp> pump(WidgetTester tester) {
    account = _Account();
    sync = _Sync(account);

    return TestApp.pump(tester, overrides: <Override>[accountGatewayProvider.overrideWithValue(account), syncProvider.overrideWith(() => sync)]);
  }

  testWidgets('without the Firebase file the screen opens from Settings and says sign-in is not ready', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    app.container(tester).read(routerProvider).go(AppRoutes.settings);
    await TestApp.settle(tester);
    await tester.tap(find.text('Đăng nhập').hitTestable());
    await TestApp.settle(tester);
    expect(find.byType(SignInScreen), findsOneWidget);

    // The two logos are drawn at one size, one under the other.
    final Finder logos = find.byType(SvgPicture);

    expect(logos, findsNWidgets(2));
    expect(tester.getSize(logos.first), tester.getSize(logos.last));
    expect(tester.getTopLeft(logos.first).dx, tester.getTopLeft(logos.last).dx);

    await tester.tap(find.text(_google));
    await tester.pump();
    expect(find.text('Đăng nhập sẽ dùng được khi Penny bật đồng bộ đám mây.'), findsOneWidget);
    expect(find.byType(SignInScreen), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a sign-in holds the whole screen, then goes back once synced', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    await app.open(tester, AppRoutes.signIn);
    expect(find.byIcon(AppIcons.back).hitTestable(), findsOneWidget);
    await tester.tap(find.text(_google));
    await tester.pump();
    expect(find.text(_running), findsOneWidget);
    // Neither button nor the header can be reached: no second sign-in, no leaving half way.
    expect(find.text(_apple).hitTestable(), findsNothing);
    expect(find.byIcon(AppIcons.back).hitTestable(), findsNothing);
    await tester.tapAt(tester.getCenter(find.text(_apple)));
    expect(sync.asked, <AccountProvider>[AccountProvider.google]);

    account.enter('u1');
    sync.answer.complete(SyncOutcome.synced);
    await TestApp.settle(tester);
    expect(find.byType(SignInScreen), findsNothing);
    expect(find.text('Đã đồng bộ'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('cancelled or refused stays on the screen, ready to try again; signed in without a sync goes back', (WidgetTester tester) async {
    final TestApp app = await pump(tester);

    await app.open(tester, AppRoutes.signIn);
    await tester.tap(find.text(_apple));
    sync.answer.complete(SyncOutcome.cancelled);
    await TestApp.settle(tester);
    expect(find.byType(AppNotice), findsNothing);
    expect(find.text(_apple), findsOneWidget);

    sync.answer = Completer<SyncOutcome>();
    await tester.tap(find.text(_apple));
    sync.answer.completeError(StateError('clean-up failed'));
    await TestApp.settle(tester);
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(AppNotice), findsOneWidget);

    sync.answer = Completer<SyncOutcome>();
    await tester.tap(find.text(_apple));
    account.enter('u1');
    sync.answer.complete(SyncOutcome.offline);
    await TestApp.settle(tester);
    expect(find.byType(SignInScreen), findsNothing);
    await app.close(tester);
  });
}
