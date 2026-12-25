import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/core/firebase/user_store.dart';
import 'package:penny/features/bills/data/bill_cloud.dart';
import 'package:penny/features/bills/data/bill_photo_store.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/sync/data/data_copier.dart';
import 'package:penny/features/sync/data/local_changes.dart';
import 'package:penny/features/sync/data/sync_service.dart';
import 'package:penny/features/sync/domain/sync_plan.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_database.dart';

/// A photo store in the cloud that runs [onUpload] while a photo goes up, after the sync has read the rows.
final class _SlowPhotos implements BillCloud {
  Future<void> Function()? onUpload;

  @override
  Future<void> upload(String path, File file) async {
    final Future<void> Function()? act = onUpload;

    onUpload = null;
    await act?.call();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => invocation.memberName == #owner ? 'u1' : super.noSuchMethod(invocation);
}

/// One phone: its own database and preferences, syncing to a shared fake cloud.
final class _Phone {
  _Phone._(this.db, this.changes, this.sync);

  static Future<_Phone> open(UserStore store, {BillPhotoStore? photos, BillCloud? cloud}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SharedPreferences.resetStatic();
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final AppDatabase db = TestDatabase.open();

    // Opened and seeded before the first sync, as Home does in the app.
    await db.select(db.wallets).get();
    final LocalChanges changes = LocalChanges(db, preferences);

    return _Phone._(db, changes, SyncService(db, store, preferences, changes, photos: photos, cloud: cloud));
  }

  final AppDatabase db;
  final LocalChanges changes;
  final SyncService sync;

  Future<String> add(int amount) => LocalTransactionRepository(db).add(
    TransactionDraft(
      kind: CategoryKind.expense,
      amount: amount,
      categoryId: 'food',
      categoryName: 'Food',
      categoryIcon: 'food',
      categoryRole: CategoryRole.spending,
      walletId: 'cash',
      note: '',
      occurredAt: DateTime(2026, 12, 14, 9),
    ),
  );

  Future<void> say(String id, String message) => db
      .into(db.quickNoteMessages)
      .insert(QuickNoteMessagesCompanion.insert(id: id, message: message, sentAt: DateTime(2026, 12, 14, 9), cards: '[]'));

  Future<Set<String>> messages() async => <String>{for (final QuickNoteMessageRow row in await db.select(db.quickNoteMessages).get()) row.message};

  Future<Set<int>> amounts() async => <int>{for (final TransactionRow row in await db.select(db.ledgerTransactions).get()) row.amount};

  Future<void> close() async {
    await changes.cancel();
    await db.close();
  }
}

void main() {
  late UserStore store;
  late _Phone a;
  late _Phone b;
  late Directory folder;
  final _SlowPhotos photos = _SlowPhotos();

  Future<Set<Object?>> cloudAmounts() async => <Object?>{for (final doc in (await store.transactions.get()).docs) doc.data()['amount']};

  setUp(() async {
    store = UserStore(FakeFirebaseFirestore(), 'u1');
    folder = await Directory.systemTemp.createTemp('penny_sync');
    a = await _Phone.open(store, photos: BillPhotoStore(root: () async => folder), cloud: photos);
    b = await _Phone.open(store);
  });
  tearDown(() async {
    await a.close();
    await b.close();
    await folder.delete(recursive: true);
  });

  test('a sync leaves the device clean, its own writes included', () async {
    await a.add(1000);
    expect(await a.sync.run(), SyncAction.upload);
    expect(a.changes.dirty, isFalse);
    expect(await a.sync.run(), SyncAction.nothing);

    expect(await b.sync.run(), SyncAction.merge);
    expect(b.changes.dirty, isFalse);
    expect(await a.sync.run(), SyncAction.download);
    expect(a.changes.dirty, isFalse);
    expect(await a.amounts(), <int>{1000});
  });

  test('a transaction added during an upload goes up with the next sync, and no download wipes it', () async {
    final String id = await a.add(1000);

    await File('${folder.path}/bill.jpg').writeAsBytes(<int>[1]);
    await LocalTransactionRepository(a.db).setBillPhoto(id, photoPath: 'bill.jpg', thumbPath: null);
    photos.onUpload = () => a.add(2000);
    expect(await a.sync.run(), SyncAction.upload);
    expect(await cloudAmounts(), <int>{1000});
    expect(a.changes.dirty, isTrue);

    // Another phone syncs in between: before the fix the next sync here was a download that lost 2000.
    await b.add(3000);
    await b.sync.run();
    expect(await a.sync.run(), SyncAction.merge);
    expect(await a.amounts(), <int>{1000, 2000, 3000});
    expect(await cloudAmounts(), <int>{1000, 2000, 3000});
    expect(a.changes.dirty, isFalse);
  });

  test('a transaction added while a download reads the cloud is not wiped by it', () async {
    await a.add(1000);
    await a.sync.run();
    await b.sync.run();
    await b.add(3000);
    await b.sync.run();

    await a.changes.syncStarted();
    await a.add(2000);
    await DataCopier(a.db, store, a.changes).toDevice();
    await a.changes.syncFinished();
    expect(await a.amounts(), <int>{1000, 2000, 3000});
    expect(a.changes.dirty, isTrue);
  });

  test('with nothing changed here, a download makes the device the cloud copy, deletions included', () async {
    final String gone = await a.add(1000);

    await a.sync.run();
    await b.sync.run();
    await a.sync.run();
    await LocalTransactionRepository(b.db).delete(gone);
    await b.add(3000);
    await b.sync.run();
    expect(await a.sync.run(), SyncAction.download);
    expect(await a.amounts(), <int>{3000});
    expect(a.changes.dirty, isFalse);
  });

  Future<Set<Object?>> cloudMessages() async => <Object?>{for (final doc in (await store.quickNoteMessages.get()).docs) doc.data()['message']};

  test('the quick note chat is uploaded, merged and downloaded', () async {
    await a.say('1', 'coffee 30k');
    expect(await a.sync.run(), SyncAction.upload);
    expect(await cloudMessages(), <String>{'coffee 30k'});

    await b.say('2', 'lunch 50k');
    expect(await b.sync.run(), SyncAction.merge);
    expect(await b.messages(), <String>{'coffee 30k', 'lunch 50k'});
    expect(await a.sync.run(), SyncAction.download);
    expect(await a.messages(), <String>{'coffee 30k', 'lunch 50k'});
    expect(a.changes.dirty, isFalse);
  });

  test('a cleared chat leaves the cloud with the next sync, and no transaction goes with it', () async {
    await a.add(1000);
    await a.say('1', 'coffee 30k');
    await a.sync.run();

    await a.db.delete(a.db.quickNoteMessages).go();
    expect(await a.sync.run(), SyncAction.upload);
    expect(await cloudMessages(), isEmpty);
    expect(await cloudAmounts(), <int>{1000});
  });
}
