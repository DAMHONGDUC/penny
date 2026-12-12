import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/features/fixed_bills/data/bill_reminder_service.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/l10n/app_localizations.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalSavedQrRepository repository;
  late FakeNotificationGateway gateway;
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('vi'));

  SavedQr power({AmountMode mode = AmountMode.last}) => SavedQr(
        id: 'power',
        name: 'Tiền điện',
        iconKey: 'utilities',
        payload: 'p',
        bankBin: '970436',
        accountNumber: '1',
        accountName: 'EVN',
        amountMode: mode,
        amount: 400000,
        categoryId: 'utilities',
        walletId: 'vcb',
        repeat: BillRepeat.monthly,
        dueDay: 15,
        createdAt: DateTime(2026, 11, 1),
      );

  setUp(() {
    db = TestDatabase.open();
    repository = LocalSavedQrRepository(db);
    gateway = FakeNotificationGateway();
  });

  tearDown(() => db.close());

  test('save and read back keep every field', () async {
    await repository.save(power());
    final SavedQr? read = await repository.get('power');

    expect(read?.dueDay, 15);
    expect(read?.remindOffsets, <int>[1, 0]);
    expect(read?.amountMode, AmountMode.last);
  });

  test('mark paid stores the period, the last amount and the use count', () async {
    await repository.save(power());
    await repository.markPaid('power', '2026-12', amount: 455000);
    final SavedQr? read = await repository.get('power');

    expect(read?.lastPaidPeriod, '2026-12');
    expect(read?.amount, 455000);
    expect(read?.useCount, 1);
  });

  test('an older period never moves the paid mark back', () async {
    await repository.save(power(mode: AmountMode.fixed));
    await repository.markPaid('power', '2026-12', amount: 1);
    await repository.markPaid('power', '2026-11');

    expect((await repository.get('power'))?.lastPaidPeriod, '2026-12');
    expect((await repository.get('power'))?.amount, 400000);
  });

  test('reschedule replaces the reminders with text that carries no amount', () async {
    await repository.save(power());
    final int count = await BillReminderService(repository, gateway).reschedule(l10n, now: DateTime(2026, 12, 9, 10));

    expect(count, 2);
    expect(gateway.scheduled.values.map((Notice n) => n.body), <String>['Tiền điện đến hạn ngày mai', 'Tiền điện đến hạn hôm nay']);
    expect(gateway.scheduled.values.every((Notice n) => !n.body.contains('400')), isTrue);
    expect(gateway.scheduled.values.first.payload, 'bill:power:2026-12');
  });
}
