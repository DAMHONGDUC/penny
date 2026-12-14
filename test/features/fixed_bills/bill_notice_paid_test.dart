import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/bills/data/bill_album.dart';
import 'package:penny/features/bills/data/bill_photo_store.dart';
import 'package:penny/features/budget/data/budget_alert_service.dart';
import 'package:penny/features/budget/data/local_budget_repository.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/data/bill_reminder_service.dart';
import 'package:penny/features/fixed_bills/data/repositories/local_saved_qr_repository.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/data/transaction_actions.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalSavedQrRepository bills;
  late LocalTransactionRepository transactions;
  late TransactionActions actions;
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('vi'));
  const List<Category> categories = <Category>[
    Category(
      id: 'utilities',
      name: 'Hoá đơn',
      iconKey: 'bills',
      kind: CategoryKind.expense,
      role: CategoryRole.spending,
      sortOrder: 0,
      inDailyBudget: false,
    ),
  ];

  SavedQr power(AmountMode mode) => SavedQr(
        id: 'power',
        name: 'Tiền điện',
        iconKey: 'bills',
        payload: 'p',
        payeeName: 'EVN',
        amountMode: mode,
        amount: 400000,
        categoryId: 'utilities',
        walletId: 'vcb',
        repeat: BillRepeat.monthly,
        dueDay: 15,
        createdAt: DateTime(2026, 11, 1),
      );

  Future<List<TransactionRecord>> recorded() => transactions.listBetween(DateTime(2000), DateTime(2100));

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final FakeNotificationGateway gateway = FakeNotificationGateway();

    db = TestDatabase.open();
    bills = LocalSavedQrRepository(db);
    transactions = LocalTransactionRepository(db);
    actions = TransactionActions(
      transactions,
      BudgetAlertService(LocalBudgetRepository(db), transactions, gateway),
      bills,
      BillReminderService(bills, gateway),
      BillPhotoStore(),
      BillAlbum(preferences),
    );
  });

  tearDown(() => db.close());

  test('Đã trả records the saved amount as paid and closes the period', () async {
    await bills.save(power(AmountMode.fixed));
    final bool done = await actions.payBillFromNotice('power', '2026-12', categories: categories, l10n: l10n);
    final List<TransactionRecord> saved = await recorded();

    expect(done, isTrue);
    expect(saved.single.amount, 400000);
    expect(saved.single.status, TransactionStatus.paid);
    expect(saved.single.savedQrId, 'power');
    expect((await bills.get('power'))?.lastPaidPeriod, '2026-12');
  });

  test('a period already paid records nothing again', () async {
    await bills.save(power(AmountMode.fixed));
    await actions.payBillFromNotice('power', '2026-12', categories: categories, l10n: l10n);
    await actions.payBillFromNotice('power', '2026-12', categories: categories, l10n: l10n);

    expect(await recorded(), hasLength(1));
  });

  test('a bill that asks its amount each time opens the app instead', () async {
    await bills.save(power(AmountMode.ask));
    final bool done = await actions.payBillFromNotice('power', '2026-12', categories: categories, l10n: l10n);

    expect(done, isFalse);
    expect(await recorded(), isEmpty);
  });

  group('Đã trả on the pay screen', () {
    TransactionDraft draft(int amount, DateTime at) => TransactionDraft(
          kind: CategoryKind.expense,
          amount: amount,
          categoryId: 'utilities',
          categoryName: 'Hoá đơn',
          categoryIcon: 'bills',
          categoryRole: CategoryRole.spending,
          walletId: 'cash',
          note: 'Tiền điện',
          occurredAt: at,
          savedQrId: 'power',
        );

    test('records this month amount as paid, no bank, and closes the due period', () async {
      final DateTime now = DateTime.now();

      await bills.save(power(AmountMode.fixed));
      await actions.payBillNow(draft(455000, now), power(AmountMode.fixed), categories: categories, l10n: l10n);

      final TransactionRecord record = (await recorded()).single;
      final SavedQr? bill = await bills.get('power');

      expect(record.status, TransactionStatus.paid);
      expect(record.amount, 455000);
      expect(record.walletId, 'cash');
      expect(bill?.lastPaidPeriod, isNotNull);
      // A fixed-mode bill keeps its own amount; only this month was different.
      expect(bill?.amount, 400000);
    });

    test('a last-mode bill remembers the amount paid for next time', () async {
      await bills.save(power(AmountMode.last));
      await actions.payBillNow(draft(455000, DateTime.now()), power(AmountMode.last), categories: categories, l10n: l10n);

      expect((await bills.get('power'))?.amount, 455000);
    });
  });
}
