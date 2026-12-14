import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/data/default_categories.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/backup/data/local_backup_service.dart';
import 'package:penny/features/backup/data/penny_backup_codec.dart';
import 'package:penny/features/backup/domain/backup_service.dart';
import 'package:penny/features/categories/data/repositories/local_category_repository.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../../../helpers/test_database.dart';

void main() {
  const String password = 'correct horse battery';
  late AppDatabase db;
  late LocalBackupService backup;

  setUp(() async {
    db = TestDatabase.open();
    backup = LocalBackupService(db);
    await LocalCategoryRepository(db).ensureMonth('2026-12');
    await LocalTransactionRepository(db).add(
      TransactionDraft(
        kind: CategoryKind.expense,
        amount: 85000,
        categoryId: 'food',
        categoryName: 'Ăn uống',
        categoryIcon: 'food',
        categoryRole: CategoryRole.spending,
        walletId: 'cash',
        note: 'Bún chả',
        occurredAt: DateTime(2026, 12, 9, 12, 30),
      ),
    );
  });

  tearDown(() => db.close());

  test('export then restore into an emptied database gives the same data back', () async {
    final Uint8List bytes = await backup.export(password);
    await db.wipe();

    final int restored = await backup.restore(bytes, password);
    final List<TransactionRow> rows = await db.select(db.ledgerTransactions).get();

    expect(restored, 1);
    expect(rows.single.note, 'Bún chả');
    expect(rows.single.occurredAt, DateTime(2026, 12, 9, 12, 30));
    expect(await db.select(db.monthCategories).get(), hasLength(DefaultCategories.all.length));
  });

  test('a v1 backup (no v2 tables, no status column) restores as paid', () async {
    final Map<String, Object?> payload = <String, Object?>{
      LocalBackupService.keySchema: 1,
      LocalBackupService.keyTemplates: <Object?>[],
      LocalBackupService.keyMonthCategories: <Object?>[],
      LocalBackupService.keyMonths: <Object?>[],
      LocalBackupService.keyWallets: <Object?>[],
      LocalBackupService.keyTransactions: <Object?>[
        <String, Object?>{
          'id': 'old',
          'monthKey': '2026-11',
          'kind': 'expense',
          'amount': 30000,
          'categoryId': 'food',
          'categoryName': 'Ăn uống',
          'categoryIcon': 'food',
          'categoryRole': 'spending',
          'walletId': 'cash',
          'note': '',
          'occurredAt': DateTime(2026, 11, 2).millisecondsSinceEpoch,
          'createdAt': DateTime(2026, 11, 2).millisecondsSinceEpoch,
          'updatedAt': DateTime(2026, 11, 2).millisecondsSinceEpoch,
        },
      ],
    };

    await backup.restore(await PennyBackupCodec.encode(payload, password), password);

    expect((await db.select(db.ledgerTransactions).getSingle()).status, 'paid');
  });

  test('a wrong password is refused and leaves the data untouched', () async {
    final Uint8List bytes = await backup.export(password);

    await expectLater(backup.restore(bytes, 'wrong'), throwsA(isA<BackupWrongPassword>()));
    expect(await db.select(db.ledgerTransactions).get(), hasLength(1));
  });

  test('a file that is not a backup is refused', () async {
    await expectLater(backup.restore(Uint8List.fromList(List<int>.filled(64, 7)), password), throwsA(isA<BackupInvalidFile>()));
  });

  test('the payload keys are pinned', () {
    expect(
      <String>[
        LocalBackupService.keySchema,
        LocalBackupService.keyTemplates,
        LocalBackupService.keyMonthCategories,
        LocalBackupService.keyMonths,
        LocalBackupService.keyTransactions,
        LocalBackupService.keyWallets,
        ...LocalBackupService.sinceV2,
      ],
      <String>[
        'schemaVersion',
        'categoryTemplates',
        'monthCategories',
        'months',
        'transactions',
        'wallets',
        'savedQrs',
        'budgetSettings',
        'budgetExcluded',
        'budgetAlerts',
        'merchants',
      ],
    );
  });
}
