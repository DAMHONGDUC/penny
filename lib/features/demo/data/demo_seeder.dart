import 'dart:math';

import '../../../core/l10n/seed_l10n.dart';
import '../../../core/db/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/utils/month_utils.dart';
import '../../budget/data/local_budget_repository.dart';
import '../../budget/domain/budget.dart';
import '../../categories/data/repositories/local_category_repository.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../fixed_bills/data/repositories/local_saved_qr_repository.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../../transactions/data/repositories/local_transaction_repository.dart';
import '../../transactions/domain/entities/transaction_record.dart';

/// One sample spend: category, note, wallet and the amount range it is drawn from.
typedef DemoSample = (String categoryId, String note, String walletId, int min, int max);

/// Fills the demo database with three months of believable activity, fixed bills, a budget and one pending QR payment.
/// Seeded random, so every fresh start looks the same.
final class DemoSeeder {
  static const int randomSeed = 7;
  static const int months = 3;
  static const int spendsPerDay = 2;
  static const int salary = 18000000;
  static const int salaryDay = 5;
  static const int rent = 4500000;
  static const int dailyBudget = 300000;

  /// Amounts are rounded to this so they read like real prices.
  static const int roundTo = 1000;

  static final List<DemoSample> samples = <DemoSample>[
    ('food', _l10n.demoPho, 'cash', 40000, 70000),
    ('food', _l10n.demoLunch, 'cash', 35000, 60000),
    ('food', _l10n.demoCoffee, 'momo', 25000, 55000),
    const ('transport', 'Grab', 'momo', 30000, 120000),
    ('transport', _l10n.demoFuel, 'cash', 60000, 100000),
    ('shopping', _l10n.demoSupermarket, 'vcb', 150000, 600000),
    ('entertainment', _l10n.demoMovie, 'momo', 90000, 200000),
    ('health', _l10n.demoPharmacy, 'cash', 50000, 250000),
  ];

  static AppLocalizations get _l10n => SeedL10n.text;

  static Future<void> seed(AppDatabase db, {DateTime? now}) async {
    final DateTime today = now ?? DateTime.now();
    final Random random = Random(randomSeed);
    final LocalCategoryRepository categories = LocalCategoryRepository(db);
    final LocalTransactionRepository transactions = LocalTransactionRepository(db);
    int count = 0;

    try {
      await db.wipe();
      for (int back = months - 1; back >= 0; back--) {
        final DateTime month = DateTime(today.year, today.month - back);
        final String monthKey = MonthUtils.keyOf(month);

        await categories.ensureMonth(monthKey);
        final Map<String, Category> byId = <String, Category>{
          for (final CategoryKind kind in CategoryKind.values)
            for (final Category c in await categories.watchMonth(monthKey, kind).first) c.id: c,
        };
        final int lastDay = back == 0 ? today.day : DateTime(month.year, month.month + 1, 0).day;

        Future<void> add(String categoryId, int amount, DateTime at, {String title = '', String walletId = 'cash'}) async {
          final Category category = byId[categoryId]!;

          await transactions.add(
            TransactionDraft(
              kind: category.kind,
              amount: amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              categoryTone: category.tone,
              walletId: walletId,
              note: '',
              title: title,
              occurredAt: at,
            ),
          );
          count++;
        }

        if (lastDay >= salaryDay) await add('salary', salary, DateTime(month.year, month.month, salaryDay, 9), walletId: 'vcb');
        await add('housing', rent, DateTime(month.year, month.month, 1, 20), title: _l10n.demoRent, walletId: 'vcb');
        for (int day = 1; day <= lastDay; day++) {
          for (int i = 0; i < spendsPerDay; i++) {
            final DemoSample sample = samples[random.nextInt(samples.length)];
            final int amount = (sample.$4 + random.nextInt(sample.$5 - sample.$4)) ~/ roundTo * roundTo;

            await add(sample.$1, amount, DateTime(month.year, month.month, day, 8 + random.nextInt(13), random.nextInt(60)), title: sample.$2, walletId: sample.$3);
          }
        }
      }
      await _fixedBillsAndPending(db, transactions, today);
      await LocalBudgetRepository(db).save(const BudgetSettings(dailyAmount: dailyBudget));
      AppLogger.info(LogFlow.settings, 'demo/seed', 'sample data filled in', <String, Object?>{'transactions': count});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'demo/seed', 'could not fill in sample data', error, stackTrace, <String, Object?>{'transactions': count});
      rethrow;
    }
  }

  static Future<void> _fixedBillsAndPending(AppDatabase db, LocalTransactionRepository transactions, DateTime today) async {
    final LocalSavedQrRepository bills = LocalSavedQrRepository(db);
    final SavedQr rentBill = _bill('demo_rent', _l10n.demoRent, 'housing', 'vcb', _rentCode, 'NGUYEN VAN CHU', AmountMode.fixed, rent, 5, today);
    final SavedQr powerBill = _bill('demo_power', _l10n.demoPower, 'bills', 'vietinbank', _powerCode, 'EVN HA NOI', AmountMode.last, 620000, 15, today);

    await bills.save(rentBill.copyWith(lastPaidPeriod: MonthUtils.keyOf(today)));
    await bills.save(powerBill);
    await transactions.add(
      TransactionDraft(
        kind: CategoryKind.expense,
        amount: 620000,
        categoryId: 'bills',
        categoryName: _l10n.seedCategoryBills,
        categoryIcon: 'bills',
        categoryRole: CategoryRole.spending,
        walletId: 'vietinbank',
        note: '',
        title: _l10n.demoPower,
        occurredAt: today,
        status: TransactionStatus.pending,
        savedQrId: powerBill.id,
      ),
    );
  }

  /// Static bank transfer codes: Vietcombank 0011004455667 and VietinBank 1122334455.
  static const String _rentCode = '00020101021138570010A00000072701270006970436011300110044556670208QRIBFTTA53037045802VN5914NGUYEN VAN CHU63040680';
  static const String _powerCode = '00020101021138540010A00000072701240006970415011011223344550208QRIBFTTA53037045802VN5910EVN HA NOI6304BED5';

  static SavedQr _bill(String id, String name, String categoryId, String walletId, String payload, String payeeName, AmountMode mode, int amount, int dueDay, DateTime now) =>
      SavedQr(
        id: id,
        name: name,
        iconKey: categoryId,
        payload: payload,
        payeeName: payeeName,
        amountMode: mode,
        amount: amount,
        categoryId: categoryId,
        walletId: walletId,
        repeat: BillRepeat.monthly,
        dueDay: dueDay,
        createdAt: now,
      );
}
