import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../bills/data/bill_cloud.dart';
import '../../bills/data/bill_photo_store.dart';
import '../../budget/data/local_budget_repository.dart';
import 'cloud_rows.dart';

/// Moves every record between the on-device database and the signed-in user's Firestore paths.
/// Unlike everyday writes these are awaited: the mode only changes once the copy has landed.
/// Bill photos follow after the records, file by file; a photo that fails never stops the move.
final class DataMigration {
  const DataMigration(this._db, this._store, {this.photos, this.cloud});

  /// A commit that has not reached the server by then is treated as offline.
  static const Duration commitTimeout = Duration(seconds: 60);

  final AppDatabase _db;
  final UserStore _store;
  final BillPhotoStore? photos;
  final BillCloud? cloud;

  /// Device → cloud. Ids are kept, so the same record moved twice is one document; the user
  /// document is marked seeded, so the default seed never overwrites the moved categories.
  Future<int> toCloud() async {
    try {
      final List<TransactionRow> transactions = await _db.select(_db.ledgerTransactions).get();
      final List<MonthCategoryRow> monthCategories = await _db.select(_db.monthCategories).get();
      final BudgetSettingsRow? budget = await (_db.select(_db.budgetSettingsRows)
            ..where(($BudgetSettingsRowsTable row) => row.id.equals(LocalBudgetRepository.settingsRowId)))
          .getSingleOrNull();
      final List<BudgetExcludedCategoryRow> excluded = await _db.select(_db.budgetExcludedCategories).get();
      final List<void Function(WriteBatch batch)> writes = <void Function(WriteBatch batch)>[
        for (final CategoryTemplateRow row in await _db.select(_db.categoryTemplates).get())
          (WriteBatch batch) => batch.set(_store.categoryTemplates.doc(row.id), CloudRows.template(row)),
        for (final MonthRow row in await _db.select(_db.months).get())
          (WriteBatch batch) => batch.set(_store.months.doc(row.monthKey), CloudRows.month(row)),
        for (final MonthCategoryRow row in monthCategories)
          (WriteBatch batch) => batch.set(_store.monthCategories(row.monthKey).doc(row.id), CloudRows.monthCategory(row)),
        for (final TransactionRow row in transactions)
          (WriteBatch batch) => batch.set(_store.transactions.doc(row.id), CloudRows.transaction(row)),
        for (final WalletRow row in await _db.select(_db.wallets).get())
          (WriteBatch batch) => batch.set(_store.wallets.doc(row.id), CloudRows.wallet(row)),
        for (final SavedQrRow row in await _db.select(_db.savedQrs).get())
          (WriteBatch batch) => batch.set(_store.savedQrs.doc(row.id), CloudRows.savedQr(row)),
        for (final MapEntry<String, List<int>> day in CloudRows.alertsByDay(await _db.select(_db.budgetAlerts).get()).entries)
          (WriteBatch batch) => batch.set(_store.budgetAlerts.doc(day.key), CloudRows.alertDay(day.value)),
        for (final MerchantCategoryRow row in await _db.select(_db.merchantCategories).get())
          (WriteBatch batch) => batch.set(_store.merchants.doc(row.merchantKey), CloudRows.merchant(row)),
        for (final ReceiptRow row in await _db.select(_db.receipts).get())
          (WriteBatch batch) => batch.set(_store.receipts.doc(row.id), CloudRows.receipt(row)),
        (WriteBatch batch) => batch.set(_store.budget, CloudRows.budget(budget, excluded)),
        (WriteBatch batch) => batch.set(_store.user, <String, Object?>{UserStore.seededAtField: CloudTime.write(DateTime.now())}, SetOptions(merge: true)),
      ];

      for (int start = 0; start < writes.length; start += CloudWrite.batchLimit) {
        final WriteBatch batch = _store.db.batch();

        for (final void Function(WriteBatch batch) write in writes.skip(start).take(CloudWrite.batchLimit)) {
          write(batch);
        }
        await batch.commit().timeout(commitTimeout);
      }
      final int uploaded = await photos?.upload(_photoPaths(transactions), to: cloud) ?? 0;

      AppLogger.info(LogFlow.storageMode, 'moved to cloud', <String, Object?>{
        'uid': _store.uid,
        'docs': writes.length,
        'transactions': transactions.length,
        'photos': uploaded,
      });

      return transactions.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'move to cloud failed', error, stackTrace, <String, Object?>{'uid': _store.uid});
      rethrow;
    }
  }

  /// Cloud → device: read from the server (never a stale cache), then replace the device data.
  Future<int> toDevice() async {
    const GetOptions server = GetOptions(source: Source.server);

    try {
      final List<QueryDocumentSnapshot<Map<String, Object?>>> months = (await _store.months.get(server)).docs;
      final List<MonthCategoryRow> monthCategories = <MonthCategoryRow>[
        for (final QueryDocumentSnapshot<Map<String, Object?>> month in months)
          for (final QueryDocumentSnapshot<Map<String, Object?>> doc in (await _store.monthCategories(month.id).get(server)).docs)
            CloudRows.monthCategoryRow(month.id, doc.id, doc.data()),
      ];
      final List<TransactionRow> transactions = await _rows(_store.transactions, CloudRows.transactionRow);
      final Map<String, Object?>? budget = (await _store.budget.get(server)).data();
      final List<CategoryTemplateRow> templates = await _rows(_store.categoryTemplates, CloudRows.templateRow);
      final List<WalletRow> wallets = await _rows(_store.wallets, CloudRows.walletRow);
      final List<SavedQrRow> savedQrs = await _rows(_store.savedQrs, CloudRows.savedQrRow);
      final List<MerchantCategoryRow> merchants = await _rows(_store.merchants, CloudRows.merchantRow);
      final List<ReceiptRow> receipts = await _rows(_store.receipts, CloudRows.receiptRow);
      final List<BudgetAlertRow> alerts = <BudgetAlertRow>[
        for (final QueryDocumentSnapshot<Map<String, Object?>> doc in (await _store.budgetAlerts.get(server)).docs) ...CloudRows.alertRows(doc.id, doc.data()),
      ];

      await _db.transaction(() async {
        await _db.wipe(reseed: templates.isEmpty);
        await _db.batch((Batch batch) {
          batch.insertAll(_db.categoryTemplates, templates, mode: InsertMode.insertOrReplace);
          batch.insertAll(_db.months, months.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => CloudRows.monthRow(doc.id, doc.data())));
          batch.insertAll(_db.monthCategories, monthCategories);
          batch.insertAll(_db.ledgerTransactions, transactions);
          batch.insertAll(_db.wallets, wallets, mode: InsertMode.insertOrReplace);
          batch.insertAll(_db.savedQrs, savedQrs);
          batch.insertAll(_db.budgetAlerts, alerts);
          batch.insertAll(_db.merchantCategories, merchants);
          batch.insertAll(_db.receipts, receipts);
          if (budget != null) {
            batch.insert(_db.budgetSettingsRows, CloudRows.budgetRow(LocalBudgetRepository.settingsRowId, budget));
            batch.insertAll(_db.budgetExcludedCategories, CloudRows.excludedRows(budget));
          }
        });
      });
      final BillCloud? remote = cloud;
      final int downloaded = remote == null ? 0 : await photos?.downloadMissing(_photoPaths(transactions), from: remote) ?? 0;

      AppLogger.info(LogFlow.storageMode, 'moved to device', <String, Object?>{
        'uid': _store.uid,
        'transactions': transactions.length,
        'months': months.length,
        'photos': downloaded,
      });

      return transactions.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'move to device failed', error, stackTrace, <String, Object?>{'uid': _store.uid});
      rethrow;
    }
  }

  static List<String?> _photoPaths(List<TransactionRow> rows) =>
      <String?>[for (final TransactionRow row in rows) ...<String?>[row.billPhotoPath, row.billThumbPath]];

  Future<List<T>> _rows<T>(CollectionReference<Map<String, Object?>> collection, T Function(String id, Map<String, Object?> data) read) async =>
      (await collection.get(const GetOptions(source: Source.server))).docs.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => read(doc.id, doc.data())).toList();
}
