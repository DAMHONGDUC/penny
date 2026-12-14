import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/transactions/domain/transaction_platform.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalTransactionRepository repository;

  setUp(() {
    db = TestDatabase.open();
    repository = LocalTransactionRepository(db);
  });
  tearDown(() => db.close());

  TransactionDraft draft({String? platformId}) => TransactionDraft(
    kind: CategoryKind.expense,
    amount: 120000,
    categoryId: 'shopping',
    categoryName: 'Shopping',
    categoryIcon: 'shopping',
    categoryRole: CategoryRole.spending,
    walletId: 'cash',
    note: '',
    occurredAt: DateTime(2026, 12, 14, 9),
    platformId: platformId,
  );

  test('the platform is saved, changed and cleared with the transaction', () async {
    final String id = await repository.add(draft(platformId: 'shopee'));
    final TransactionRecord saved = (await repository.get(id))!;

    expect(saved.platformId, 'shopee');
    await repository.update(id, saved.toDraft().copyWith(platform: (id: 'grab')));
    expect((await repository.get(id))!.platformId, 'grab');
    // Another edit leaves the platform as it is; only an explicit none clears it.
    await repository.update(id, (await repository.get(id))!.toDraft().copyWith(amount: 99000));
    expect((await repository.get(id))!.platformId, 'grab');
    await repository.update(id, (await repository.get(id))!.toDraft().copyWith(platform: (id: null)));
    expect((await repository.get(id))!.platformId, isNull);
  });

  test('every platform has a unique id, and an unknown id reads as none', () {
    final Set<String> ids = TransactionPlatforms.all.map((TransactionPlatform p) => p.id).toSet();

    expect(ids, hasLength(TransactionPlatforms.all.length));
    expect(TransactionPlatforms.byId('shopee')?.name, 'Shopee');
    expect(TransactionPlatforms.byId('gone'), isNull);
    expect(TransactionPlatforms.byId(null), isNull);
  });

  test('Grab, Shopee, TikTok Shop and Xanh SM, each with its app icon on disk', () {
    expect(TransactionPlatforms.all.map((TransactionPlatform p) => p.name), <String>['Grab', 'Shopee', 'TikTok Shop', 'Xanh SM']);
    for (final TransactionPlatform platform in TransactionPlatforms.all) {
      expect(File(platform.logoAsset).existsSync(), isTrue, reason: platform.logoAsset);
    }
  });
}
