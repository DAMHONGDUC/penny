import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/sync/data/cloud_rows.dart';

void main() {
  final DateTime at = DateTime(2026, 12, 9, 8, 12);

  test('a category template comes back the same', () {
    const CategoryTemplateRow row = CategoryTemplateRow(
      id: 'food',
      name: 'Ăn uống',
      iconKey: 'food',
      kind: 'expense',
      role: 'spending',
      sortOrder: 3,
      inDailyBudget: false,
      hidden: true,
      secondary: true,
      tone: 6,
    );

    expect(CloudRows.templateRow(row.id, CloudRows.template(row)), row);
  });

  test('a document from before the sections puts the wide set in Secondary and the rest in Main', () {
    expect(CloudRows.templateRow('restaurant', const <String, Object?>{}).secondary, isTrue);
    expect(CloudRows.templateRow('food', const <String, Object?>{}).secondary, isFalse);
  });

  test('a month category keeps its month', () {
    const MonthCategoryRow row = MonthCategoryRow(
      monthKey: '2026-12',
      id: 'food',
      name: 'Ăn uống',
      iconKey: 'food',
      kind: 'expense',
      role: 'spending',
      sortOrder: 0,
      inDailyBudget: true,
      hidden: false,
      secondary: true,
    );

    expect(CloudRows.monthCategoryRow(row.monthKey, row.id, CloudRows.monthCategory(row)), row);
  });

  test('a transaction keeps its dates, status, fixed bill and photo', () {
    final TransactionRow row = TransactionRow(
      id: 't1',
      monthKey: '2026-12',
      kind: 'expense',
      amount: 620000,
      categoryId: 'bills',
      categoryName: 'Hoá đơn',
      categoryIcon: 'bills',
      categoryRole: 'fixed',
      categoryTone: 3,
      placeName: 'Phở Thìn',
      latitude: 21.01845,
      longitude: 105.8552,
      title: 'Tiền điện',
      walletId: 'bank',
      note: 'điện',
      occurredAt: at,
      createdAt: at.add(const Duration(minutes: 1)),
      updatedAt: at.add(const Duration(minutes: 2)),
      status: 'pending',
      savedQrId: 'q1',
      billPhotoPath: 'bills/t1.jpg',
      billThumbPath: 'bills/t1_thumb.jpg',
    );

    expect(CloudRows.transactionRow(row.id, CloudRows.transaction(row)), row);
  });

  test('a fixed bill keeps its reminder offsets as the local comma text', () {
    final SavedQrRow row = SavedQrRow(
      id: 'q1',
      kind: 'income',
      name: 'Điện',
      description: 'Tiền điện nhà trọ',
      iconKey: 'bolt',
      payload: '000201',
      payeeName: 'EVN',
      amountMode: 'last',
      amount: 620000,
      categoryId: 'bills',
      walletId: 'bank',
      repeat: 'monthly',
      dueDay: 15,
      dueDate: null,
      remindOn: false,
      remindOffsets: '3,1,0',
      remindMinutes: 480,
      remindOverdue: false,
      lastPaidPeriod: '2026-11',
      useCount: 4,
      createdAt: at,
    );

    expect(CloudRows.savedQr(row)['remindOffsets'], <int>[3, 1, 0]);
    expect(CloudRows.savedQrRow(row.id, CloudRows.savedQr(row)), row);
  });

  test('budget settings and excluded categories share one document', () {
    const BudgetSettingsRow row = BudgetSettingsRow(id: 1, dailyAmount: 300000, notify: false, alertAt50: false, alertAt80: true, alertOver: true, hideAmounts: false);
    const List<BudgetExcludedCategoryRow> excluded = <BudgetExcludedCategoryRow>[
      BudgetExcludedCategoryRow(categoryId: 'rent'),
      BudgetExcludedCategoryRow(categoryId: 'bills'),
    ];
    final Map<String, Object?> doc = CloudRows.budget(row, excluded);

    expect(CloudRows.budgetRow(1, doc), row);
    expect(CloudRows.excludedRows(doc).map((BudgetExcludedCategoryRow e) => e.categoryId).toSet(), <String>{'rent', 'bills'});
  });

  test('budget alerts group by day and come back as one row per threshold', () {
    const List<BudgetAlertRow> rows = <BudgetAlertRow>[
      BudgetAlertRow(dayKey: '2026-12-09', threshold: 80),
      BudgetAlertRow(dayKey: '2026-12-09', threshold: 100),
      BudgetAlertRow(dayKey: '2026-12-10', threshold: 80),
    ];
    final Map<String, List<int>> days = CloudRows.alertsByDay(rows);

    expect(days.length, 2);
    expect(<BudgetAlertRow>[for (final MapEntry<String, List<int>> day in days.entries) ...CloudRows.alertRows(day.key, CloudRows.alertDay(day.value))], rows);
  });

  test('wallets, credit cards, merchants, receipts and months come back the same', () {
    const WalletRow wallet = WalletRow(id: 'cash', name: 'Tiền mặt', sortOrder: 0, kind: 'standard', hidden: false);
    const WalletRow hiddenBank = WalletRow(id: 'mbbank', name: 'MB Bank', sortOrder: 12, kind: 'standard', hidden: true);
    final WalletRow card = WalletRow(id: 'visa', name: 'Visa', sortOrder: 4, kind: 'credit', creditOwed: 3200000, creditOwedAt: at, hidden: false);
    final MerchantCategoryRow merchant = MerchantCategoryRow(merchantKey: '970436_0123', categoryId: 'food', displayName: 'Phở', updatedAt: at);
    final ReceiptRow receipt = ReceiptRow(id: 'vcb_1', transactionId: 't1', amount: 620000, occurredAt: at, source: 'photo', createdAt: at);
    final MonthRow month = MonthRow(monthKey: '2026-12', initializedAt: at);

    expect(CloudRows.walletRow(wallet.id, CloudRows.wallet(wallet)), wallet);
    expect(CloudRows.walletRow(card.id, CloudRows.wallet(card)), card);
    expect(CloudRows.walletRow(hiddenBank.id, CloudRows.wallet(hiddenBank)), hiddenBank);
    // A source written before v14 has no hidden field: it stays shown.
    expect(CloudRows.walletRow('cash', <String, Object?>{'name': 'Tiền mặt', 'sortOrder': 0, 'kind': 'standard'}).hidden, isFalse);
    expect(CloudRows.merchantRow(merchant.merchantKey, CloudRows.merchant(merchant)), merchant);
    expect(CloudRows.receiptRow(receipt.id, CloudRows.receipt(receipt)), receipt);
    expect(CloudRows.monthRow(month.monthKey, CloudRows.month(month)), month);
  });
}
