import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/features/budget/data/budget_alert_service.dart';
import 'package:penny/features/budget/data/local_budget_repository.dart';
import 'package:penny/features/budget/domain/budget.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/l10n/app_localizations.dart';

import '../../helpers/fake_notifications.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalBudgetRepository budget;
  late LocalTransactionRepository transactions;
  late FakeNotificationGateway gateway;
  late BudgetAlertService service;
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('vi'));
  final DateTime now = DateTime(2026, 12, 9, 18);

  Future<TransactionRecord> spend(int amount) async {
    final String id = await transactions.add(
      TransactionDraft(
        kind: CategoryKind.expense,
        amount: amount,
        categoryId: 'food',
        categoryName: 'Ăn uống',
        categoryIcon: 'food',
        categoryRole: CategoryRole.spending,
        walletId: 'cash',
        note: '',
        occurredAt: now,
      ),
    );

    return (await transactions.get(id))!;
  }

  setUp(() {
    db = TestDatabase.open();
    budget = LocalBudgetRepository(db);
    transactions = LocalTransactionRepository(db);
    gateway = FakeNotificationGateway();
    service = BudgetAlertService(budget, transactions, gateway);
  });

  tearDown(() => db.close());

  test('settings round-trip with excluded categories', () async {
    await budget.save(const BudgetSettings(dailyAmount: 300000, excludedCategoryIds: <String>{'housing'}, hideAmounts: false));
    final BudgetSettings read = await budget.read();

    expect(read.dailyAmount, 300000);
    expect(read.excludedCategoryIds, <String>{'housing'});
    expect(read.hideAmounts, isFalse);
  });

  test('no budget, no check', () async {
    expect(await service.afterSave(await spend(900000), categories: const [], l10n: l10n, now: now), isEmpty);
    expect(gateway.shown, isEmpty);
  });

  test('80% alerts once a day, then over alerts once; hidden text has no amount', () async {
    await budget.save(const BudgetSettings(dailyAmount: 500000));

    expect(await service.afterSave(await spend(410000), categories: const [], l10n: l10n, now: now), <int>[50, 80]);
    expect(await service.afterSave(await spend(10000), categories: const [], l10n: l10n, now: now), isEmpty);
    expect(await service.afterSave(await spend(100000), categories: const [], l10n: l10n, now: now), <int>[100]);
    expect(gateway.shown.map((Notice n) => n.body), <String>[l10n.budgetNoticeUsedHidden(80), l10n.budgetNoticeOverHidden]);
  });

  test('half the budget alerts on its own, unless it is switched off', () async {
    await budget.save(const BudgetSettings(dailyAmount: 500000));
    expect(await service.afterSave(await spend(250000), categories: const [], l10n: l10n, now: now), <int>[50]);
    expect(gateway.shown.single.body, l10n.budgetNoticeUsedHidden(50));
    expect(gateway.shown.single.id, NoticeIds.budgetHalf);
  });

  test('with the 50% alert off, passing half says nothing', () async {
    await budget.save(const BudgetSettings(dailyAmount: 500000, alertAt50: false));
    expect((await budget.read()).alertAt50, isFalse);
    expect(await service.afterSave(await spend(250000), categories: const [], l10n: l10n, now: now), isEmpty);
  });

  test('one save past every threshold raises only the 100% alert', () async {
    await budget.save(const BudgetSettings(dailyAmount: 500000));
    expect(await service.afterSave(await spend(600000), categories: const [], l10n: l10n, now: now), <int>[50, 80, 100]);
    expect(gateway.shown.single.id, NoticeIds.budgetOver);
    expect(await budget.sentOn(BudgetMath.dayKey(now)), <int>{50, 80, 100});
  });

  test('with amounts shown the text names spent and limit', () {
    const BudgetSettings settings = BudgetSettings(dailyAmount: 500000, hideAmounts: false);

    expect(BudgetAlertService.text(l10n, settings, 80, 420000), contains('420.000'));
    expect(BudgetAlertService.text(l10n, settings, 100, 560000), contains('60.000'));
  });

  test('at exactly the limit the 100% alert says reached, not over', () {
    const BudgetSettings settings = BudgetSettings(dailyAmount: 500000, hideAmounts: false);

    expect(BudgetAlertService.text(l10n, settings, 100, 500000), l10n.budgetNoticeReached('500.000${l10n.currencySuffix}'));
  });
}
