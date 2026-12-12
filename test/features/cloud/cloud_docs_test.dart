import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/budget/data/cloud/budget_doc.dart';
import 'package:penny/features/budget/domain/budget.dart';
import 'package:penny/features/categories/data/cloud/category_doc.dart';
import 'package:penny/features/categories/data/default_categories.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/data/cloud/saved_qr_doc.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/transactions/data/cloud/transaction_doc.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 11, 13, 5);
  final DateTime paidAt = DateTime(2026, 12, 10, 20, 30);
  final TransactionDraft draft = TransactionDraft(
    kind: CategoryKind.expense,
    amount: 620000,
    categoryId: 'bills',
    categoryName: 'Hoá đơn',
    categoryIcon: 'bills',
    categoryRole: CategoryRole.spending,
    walletId: 'vcb',
    note: 'EVN',
    occurredAt: DateTime(2026, 12, 10, 20, 30),
    status: TransactionStatus.pending,
    savedQrId: 'bill-1',
  );

  group('TransactionDoc', () {
    test('a created document reads back as the draft, with the rules-checked fields', () {
      final Map<String, Object?> data = TransactionDoc.create(draft, now);
      final TransactionRecord record = TransactionDoc.read('t1', data);

      expect(data[TransactionDoc.monthKey], '2026-12');
      expect(data[TransactionDoc.kind], 'expense');
      expect(data[TransactionDoc.occurredAt], isA<Timestamp>());
      expect(record.id, 't1');
      expect(record.amount, 620000);
      expect(record.occurredAt, paidAt);
      expect(record.status, TransactionStatus.pending);
      expect(record.savedQrId, 'bill-1');
      expect(record.billPhotoPath, isNull);
      expect(TransactionDoc.createdOf(data), now);
    });

    test('an edit leaves status, photo and fixed bill alone', () {
      final Map<String, Object?> data = TransactionDoc.editable(draft, now);

      expect(data.containsKey(TransactionDoc.status), isFalse);
      expect(data.containsKey(TransactionDoc.billPhotoPath), isFalse);
      expect(data.containsKey(TransactionDoc.savedQrId), isFalse);
      expect(data.containsKey(TransactionDoc.createdAt), isFalse);
    });
  });

  group('CategoryDoc', () {
    test('a month category reads back unchanged', () {
      const Category category = Category(
        id: 'c1',
        name: 'Cà phê',
        iconKey: 'coffee',
        kind: CategoryKind.expense,
        role: CategoryRole.spending,
        sortOrder: 4,
        inDailyBudget: false,
        hidden: true,
      );
      final Category read = CategoryDoc.read('c1', CategoryDoc.write(category));

      expect(read.name, 'Cà phê');
      expect(read.sortOrder, 4);
      expect(read.inDailyBudget, isFalse);
      expect(read.hidden, isTrue);
    });

    test('a seeded template keeps the default role and budget flag', () {
      final DefaultCategory savings = DefaultCategories.all.firstWhere((DefaultCategory c) => c.id == 'savings');
      final Category read = CategoryDoc.read(savings.id, CategoryDoc.fromDefault(savings, 10));

      expect(read.role, CategoryRole.savings);
      expect(read.inDailyBudget, isFalse);
      expect(read.sortOrder, 10);
      expect(read.hidden, isFalse);
    });
  });

  group('BudgetDoc', () {
    test('no document reads as the defaults', () {
      final BudgetSettings settings = BudgetDoc.read(null);

      expect(settings.dailyAmount, isNull);
      expect(settings.alertAt80, isTrue);
      expect(settings.hideAmounts, isTrue);
      expect(settings.excludedCategoryIds, isEmpty);
      expect(BudgetDoc.readThresholds(null), isEmpty);
    });

    test('saved settings read back, and the thresholds sent that day', () {
      const BudgetSettings saved = BudgetSettings(dailyAmount: 300000, excludedCategoryIds: <String>{'housing', 'bills'}, alertOver: false);
      final BudgetSettings read = BudgetDoc.read(BudgetDoc.write(saved));

      expect(read.dailyAmount, 300000);
      expect(read.excludedCategoryIds, <String>{'housing', 'bills'});
      expect(read.alertOver, isFalse);
      expect(BudgetDoc.readThresholds(<String, Object?>{BudgetDoc.thresholds: <Object?>[80, 100]}), <int>{80, 100});
    });
  });

  group('SavedQrDoc', () {
    final SavedQr bill = SavedQr(
      id: 'q1',
      name: 'Tiền điện',
      iconKey: 'bills',
      payload: '000201',
      bankBin: '970415',
      accountNumber: '1234',
      accountName: 'EVN HA NOI',
      amountMode: AmountMode.last,
      amount: 620000,
      categoryId: 'bills',
      walletId: 'vietinbank',
      repeat: BillRepeat.monthly,
      dueDay: 15,
      dueDate: DateTime(2027, 1, 15),
      remindOffsets: const <int>[3, 0],
      remindMinutes: 8 * 60,
      lastPaidPeriod: '2026-11',
      useCount: 2,
      createdAt: DateTime(2026, 6, 1),
    );

    test('a bill reads back with its dates and reminder list', () {
      final SavedQr read = SavedQrDoc.read('q1', SavedQrDoc.write(bill));

      expect(read.amountMode, AmountMode.last);
      expect(read.dueDay, 15);
      expect(read.dueDate, DateTime(2027, 1, 15));
      expect(read.remindOffsets, <int>[3, 0]);
      expect(read.remindMinutes, 8 * 60);
      expect(read.lastPaidPeriod, '2026-11');
      expect(read.createdAt, DateTime(2026, 6, 1));
    });

    test('paying keeps the latest period and remembers a last-mode amount', () {
      final SavedQr paid = bill.paidFor('2026-12', amount: 650000);
      final SavedQr older = bill.paidFor('2026-10');

      expect(paid.lastPaidPeriod, '2026-12');
      expect(paid.useCount, 3);
      expect(paid.amount, 650000);
      expect(older.lastPaidPeriod, '2026-11');
      expect(older.amount, 620000);
    });
  });
}
