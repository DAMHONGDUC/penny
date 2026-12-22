import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/features/log_reminder/data/log_reminder_service.dart';
import 'package:penny/features/log_reminder/domain/log_reminder.dart';
import 'package:penny/features/notifications/data/inbox_notification_gateway.dart';
import 'package:penny/features/notifications/data/local_inbox_repository.dart';
import 'package:penny/l10n/app_localizations.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/test_database.dart';

void main() {
  const LogReminder all = LogReminder(on: true, nudges: <LogSlot, LogNudge>{});
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('vi'));
  final DateTime now = DateTime(2026, 12, 31, 13);

  test('three daily nudges: a time already past starts tomorrow', () async {
    final FakeNotificationGateway gateway = FakeNotificationGateway();

    expect(await LogReminderService(gateway).reschedule(l10n, all, now: now), 3);
    expect(gateway.scheduled.values.map((Notice n) => n.at), <DateTime>[DateTime(2027, 1, 1, 8, 30), DateTime(2027, 1, 1, 12, 30), DateTime(2026, 12, 31, 19)]);
    expect(gateway.scheduled.values.every((Notice n) => n.daily && n.payload == NoticePayload.log), isTrue);
    expect(gateway.scheduled.values.map((Notice n) => n.body), <String>[l10n.logNoticeMorning, l10n.logNoticeNoon, l10n.logNoticeEvening]);
  });

  test('a slot turned off, then the master switch, takes what was scheduled away', () async {
    final FakeNotificationGateway gateway = FakeNotificationGateway();
    final LogReminderService service = LogReminderService(gateway);

    await service.reschedule(l10n, all, now: now);
    await service.reschedule(l10n, all.withNudge(LogSlot.noon, (on: false, minutes: 750)), now: now);
    expect(gateway.scheduled.keys, <int>[NoticeIds.logFirst, NoticeIds.logFirst + 2]);

    await service.reschedule(l10n, all.copyWith(on: false), now: now);
    expect(gateway.scheduled, isEmpty);
  });

  test('a daily nudge reaches the OS but is not listed on the Notifications screen', () async {
    final db = TestDatabase.open();
    final FakeNotificationGateway inner = FakeNotificationGateway();

    await LogReminderService(InboxNotificationGateway(inner, () => LocalInboxRepository(db), clock: () => now)).reschedule(l10n, all, now: now);
    expect(inner.scheduled, hasLength(3));
    expect(await db.select(db.inboxEntries).get(), isEmpty);
    await db.close();
  });
}
