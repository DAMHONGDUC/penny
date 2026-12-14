import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/notifications/data/inbox_notes.dart';
import 'package:penny/features/notifications/data/inbox_notification_gateway.dart';
import 'package:penny/features/notifications/data/local_inbox_repository.dart';
import 'package:penny/features/notifications/domain/inbox_entry.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/l10n/app_localizations.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalInboxRepository inbox;
  late FakeNotificationGateway os;
  late DateTime now;
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('vi'));

  Future<List<InboxEntry>> due() => inbox.watchDue(now).first;

  setUp(() {
    db = TestDatabase.open();
    inbox = LocalInboxRepository(db);
    os = FakeNotificationGateway();
    now = DateTime(2026, 12, 14, 9);
  });

  tearDown(() => db.close());

  InboxNotificationGateway gateway() => InboxNotificationGateway(os, () => inbox, clock: () => now);

  group('repository', () {
    InboxEntry entry(String id, DateTime at, {int? noticeId, DateTime? readAt}) =>
        InboxEntry(id: id, noticeId: noticeId, title: 'Penny', body: id, payload: 'budget', fireAt: at, readAt: readAt);

    test('lists only what is due, newest first, and counts the unread', () async {
      await inbox.add(entry('old', DateTime(2026, 12, 12, 8)));
      await inbox.add(entry('new', DateTime(2026, 12, 14, 8)));
      await inbox.add(entry('later', DateTime(2026, 12, 20, 8)));

      expect((await due()).map((InboxEntry e) => e.id), <String>['new', 'old']);
      expect(await inbox.watchUnread(now).first, 2);
    });

    test('markRead and markAllRead clear the count', () async {
      await inbox.add(entry('a', DateTime(2026, 12, 13)));
      await inbox.add(entry('b', DateTime(2026, 12, 13, 1)));
      await inbox.add(entry('c', DateTime(2026, 12, 13, 2)));

      await inbox.markRead('a', now);
      expect(await inbox.watchUnread(now).first, 2);
      expect((await due()).firstWhere((InboxEntry e) => e.id == 'a').isRead, isTrue);

      await inbox.markAllRead(now);
      expect(await inbox.watchUnread(now).first, 0);
    });

    test('dropUpcoming keeps what already fired', () async {
      await inbox.add(entry('fired', DateTime(2026, 12, 13), noticeId: 1000));
      await inbox.add(entry('planned', DateTime(2026, 12, 20), noticeId: 1000));
      await inbox.dropUpcoming(1000, now);

      expect((await inbox.watchDue(DateTime(2027)).first).map((InboxEntry e) => e.id), <String>['fired']);
    });
  });

  group('gateway', () {
    test('a shown notice is kept with the full text and its amount', () async {
      await gateway().show(
        const Notice(id: 1, title: 'Penny', body: '80% of today', inboxBody: 'Spent 240.000đ of 300.000đ', payload: 'budget'),
      );

      final InboxEntry kept = (await due()).single;

      expect(os.shown, hasLength(1));
      expect(kept.body, 'Spent 240.000đ of 300.000đ');
      expect(kept.isRead, isFalse);
    });

    test('a scheduled notice appears only once it is due, and a replan replaces it', () async {
      final InboxNotificationGateway g = gateway();
      final DateTime at = DateTime(2026, 12, 15, 9);

      await g.schedule(Notice(id: 1000, title: 'Penny', body: 'Tiền điện', payload: 'bill:power:2026-12', at: at, amount: 400000, flow: NoticeFlow.fixedBill));
      expect(await due(), isEmpty);
      expect(os.scheduled, hasLength(1));

      await g.cancel(1000);
      await g.schedule(Notice(id: 1000, title: 'Penny', body: 'Tiền điện', payload: 'bill:power:2026-12', at: at, amount: 450000, flow: NoticeFlow.fixedBill));
      now = DateTime(2026, 12, 15, 10);

      final InboxEntry kept = (await due()).single;

      expect(kept.amount, 450000);
      expect(kept.flow, NoticeFlow.fixedBill);
      expect(kept.fireAt, at);
    });
  });

  group('notes', () {
    late LocalTransactionRepository transactions;

    setUp(() => transactions = LocalTransactionRepository(db));

    Future<TransactionRecord> record(CategoryKind kind, int amount, {TransactionStatus status = TransactionStatus.paid}) async {
      final String id = await transactions.add(
        TransactionDraft(
          kind: kind,
          amount: amount,
          categoryId: 'food',
          categoryName: 'Ăn uống',
          categoryIcon: 'food',
          categoryRole: CategoryRole.spending,
          walletId: 'cash',
          note: '',
          title: 'Cà phê',
          occurredAt: now,
          status: status,
        ),
      );

      return (await transactions.get(id))!;
    }

    test('an expense, an income and a pending payment each name their amount and lead to their screen', () async {
      final InboxNotes notes = InboxNotes(() => inbox, clock: () => now);
      final TransactionRecord spent = await record(CategoryKind.expense, 45000);
      final TransactionRecord got = await record(CategoryKind.income, 9000000);
      final TransactionRecord waiting = await record(CategoryKind.expense, 120000, status: TransactionStatus.pending);

      await notes.saved(spent, l10n);
      await notes.saved(got, l10n);
      await notes.saved(waiting, l10n);
      await notes.confirmed(waiting, l10n);

      final Map<String, InboxEntry> byBody = <String, InboxEntry>{for (final InboxEntry e in await due()) e.body: e};

      expect(byBody['Đã chi: Cà phê']?.amount, 45000);
      expect(byBody['Đã chi: Cà phê']?.payload, 'tx:${spent.id}');
      expect(byBody['Đã chi: Cà phê']?.flow, NoticeFlow.out);
      expect(byBody['Đã nhận: Cà phê']?.amount, 9000000);
      expect(byBody['Đã nhận: Cà phê']?.flow, NoticeFlow.income);
      expect(byBody['Chờ bạn xác nhận: Cà phê']?.payload, 'pending:${waiting.id}');
      expect(byBody['Đã xác nhận trả: Cà phê']?.amount, 120000);
    });
  });
}
