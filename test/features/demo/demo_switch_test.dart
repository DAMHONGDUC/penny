import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/notifications/providers.dart';
import 'package:penny/features/demo/providers.dart';
import 'package:penny/l10n/app_localizations_vi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';

/// The switch on real database files, as on a phone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late ProviderContainer container;

  setUp(() async {
    await initializeDateFormatting('vi');
    folder = Directory.systemTemp.createTempSync('penny_demo_switch');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall _) async => folder.path,
    );
    SharedPreferences.setMockInitialValues(<String, Object>{});
    container = ProviderContainer(
      overrides: <Override>[
        preferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        notificationGatewayProvider.overrideWithValue(FakeNotificationGateway()),
      ],
    );
  });
  tearDown(() async {
    for (final String name in <String>[AppDatabase.fileName, AppDatabase.demoFileName]) {
      await container.read(databaseFileProvider(name)).close();
    }
    container.dispose();
    folder.deleteSync(recursive: true);
  });

  Future<void> turn(bool on) => container.read(demoActionsProvider).set(on, AppLocalizationsVi());
  Future<int> transactions(AppDatabase db) async => (await db.select(db.ledgerTransactions).get()).length;

  test('each file is opened once, and what listens to it goes on after the switch', () async {
    final AppDatabase real = container.read(databaseProvider);
    int heard = 0;
    final StreamSubscription<Object?> listener = real.select(real.wallets).watch().listen((_) => heard++);

    await turn(true);
    final AppDatabase demo = container.read(databaseProvider);

    expect(demo, isNot(same(real)));
    expect((await transactions(real), await transactions(demo) > 0), (0, true));

    final int before = heard;

    await real.delete(real.wallets).go();
    await pumpEventQueue();
    expect(heard, greaterThan(before));

    await turn(false);
    expect(container.read(databaseProvider), same(real));
    await turn(true);
    expect(container.read(databaseProvider), same(demo));
    await listener.cancel();
  });

  test('turned off and on again while it fills: nothing fails, and it fills once', () async {
    final Future<void> first = turn(true);

    await pumpEventQueue();
    await turn(false);
    await Future.wait(<Future<void>>[first, turn(true), turn(true)]);
    final int filled = await transactions(container.read(databaseProvider));

    await turn(false);
    await turn(true);
    expect(await transactions(container.read(databaseProvider)), filled);
  });
}
