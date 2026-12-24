import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../bills/data/bill_cloud.dart';
import '../../bills/data/bill_photo_store.dart';
import '../../budget/data/local_budget_repository.dart';
import '../../quick_note/domain/note_message_repository.dart';
import 'cloud_rows.dart';
import 'local_changes.dart';

/// Copies every record between the device database and the user's Firestore paths, awaited, before the mode changes.
/// Bill photos follow file by file; a photo that fails never stops the move.
final class DataCopier {
  const DataCopier(this._db, this._store, this._changes, {this.photos, this.cloud});

  /// A commit that has not reached the server by then is treated as offline.
  static const Duration commitTimeout = Duration(seconds: 60);

  final AppDatabase _db;
  final UserStore _store;
  final LocalChanges _changes;
  final BillPhotoStore? photos;
  final BillCloud? cloud;

  /// Device → cloud, ids kept. With [prune] the cloud copy becomes exactly the device data,
  /// so documents deleted here are deleted there too.
  Future<int> toCloud({bool prune = false}) async {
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
        for (final QuickNoteMessageRow row in await _db.select(_db.quickNoteMessages).get())
          (WriteBatch batch) => batch.set(_store.quickNoteMessages.doc(row.id), CloudRows.quickNote(row)),
        (WriteBatch batch) => batch.set(_store.budget, CloudRows.budget(budget, excluded)),
      ];

      for (int start = 0; start < writes.length; start += CloudWrite.batchLimit) {
        final WriteBatch batch = _store.db.batch();

        for (final void Function(WriteBatch batch) write in writes.skip(start).take(CloudWrite.batchLimit)) {
          write(batch);
        }
        await batch.commit().timeout(commitTimeout);
      }
      final int pruned = prune ? await _prune(transactions, monthCategories) : 0;
      final int uploaded = await photos?.upload(_photoPaths(transactions), to: cloud) ?? 0;

      AppLogger.special(LogFlow.sync, 'upload/finish', 'phone data moved to the cloud', <String, Object?>{
        'uid': _store.uid,
        'docs': writes.length,
        'pruned': pruned,
        'transactions': transactions.length,
        'photos': uploaded,
      });

      return transactions.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, 'upload/finish', 'could not move the phone data to the cloud', error, stackTrace, <String, Object?>{'uid': _store.uid});
      rethrow;
    }
  }

  /// Cloud → device: read from the server (never a stale cache), then replace the device data. Something the user
  /// changed while it was read turns this into a merge, so that change is not wiped.
  Future<int> toDevice() => _intoDevice(replace: true);

  /// Cloud → device without losing anything here: cloud records the device lacks are added, and
  /// where both have the same record the device's copy stays. The sync then uploads the union.
  Future<int> mergeIntoDevice() => _intoDevice(replace: false);

  Future<int> _intoDevice({required bool replace}) async {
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
      final List<QuickNoteMessageRow> messages = await _rows(_store.quickNoteMessages, CloudRows.quickNoteRow);
      final List<BudgetAlertRow> alerts = <BudgetAlertRow>[
        for (final QueryDocumentSnapshot<Map<String, Object?>> doc in (await _store.budgetAlerts.get(server)).docs) ...CloudRows.alertRows(doc.id, doc.data()),
      ];

      await _changes.apply((bool changed) async {
        final bool wipe = replace && !changed;
        final InsertMode keep = wipe ? InsertMode.insert : InsertMode.insertOrIgnore;

        if (replace && changed) AppLogger.special(LogFlow.sync, 'download/turnIntoMerge', 'data changed during the download, merging instead of replacing', <String, Object?>{'uid': _store.uid});
        if (wipe) await _db.wipe(reseed: templates.isEmpty);
        await _db.batch((Batch batch) {
          batch.insertAll(_db.categoryTemplates, templates, mode: wipe ? InsertMode.insertOrReplace : keep);
          batch.insertAll(_db.months, months.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => CloudRows.monthRow(doc.id, doc.data())), mode: keep);
          batch.insertAll(_db.monthCategories, monthCategories, mode: keep);
          batch.insertAll(_db.ledgerTransactions, transactions, mode: keep);
          batch.insertAll(_db.wallets, wallets, mode: wipe ? InsertMode.insertOrReplace : keep);
          batch.insertAll(_db.savedQrs, savedQrs, mode: keep);
          batch.insertAll(_db.budgetAlerts, alerts, mode: keep);
          batch.insertAll(_db.merchantCategories, merchants, mode: keep);
          batch.insertAll(_db.receipts, receipts, mode: keep);
          // A merge keeps this device's budget settings; a download takes the cloud's.
          if (budget != null && wipe) {
            batch.insert(_db.budgetSettingsRows, CloudRows.budgetRow(LocalBudgetRepository.settingsRowId, budget));
            batch.insertAll(_db.budgetExcludedCategories, CloudRows.excludedRows(budget));
          }
        });
        await _insertMessages(messages, keep);
      });
      final BillCloud? remote = cloud;
      final int downloaded = remote == null ? 0 : await photos?.downloadMissing(_photoPaths(transactions), from: remote) ?? 0;

      AppLogger.special(LogFlow.sync, replace ? 'download/replace' : 'download/merge', replace ? 'phone data replaced with the cloud data' : 'cloud data merged into the phone data', <String, Object?>{
        'uid': _store.uid,
        'transactions': transactions.length,
        'months': months.length,
        'photos': downloaded,
      });

      return transactions.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.sync, replace ? 'download/replace' : 'download/merge', 'could not bring the cloud data to the phone', error, stackTrace, <String, Object?>{'uid': _store.uid});
      rethrow;
    }
  }

  /// Deletes cloud documents whose record is no longer on the device; returns how many.
  Future<int> _prune(List<TransactionRow> transactions, List<MonthCategoryRow> monthCategories) async {
    const GetOptions server = GetOptions(source: Source.server);
    final Map<CollectionReference<Map<String, Object?>>, Set<String>> kept = <CollectionReference<Map<String, Object?>>, Set<String>>{
      _store.transactions: <String>{for (final TransactionRow row in transactions) row.id},
      _store.categoryTemplates: <String>{for (final CategoryTemplateRow row in await _db.select(_db.categoryTemplates).get()) row.id},
      _store.months: <String>{for (final MonthRow row in await _db.select(_db.months).get()) row.monthKey},
      _store.wallets: <String>{for (final WalletRow row in await _db.select(_db.wallets).get()) row.id},
      _store.savedQrs: <String>{for (final SavedQrRow row in await _db.select(_db.savedQrs).get()) row.id},
      _store.merchants: <String>{for (final MerchantCategoryRow row in await _db.select(_db.merchantCategories).get()) row.merchantKey},
      _store.receipts: <String>{for (final ReceiptRow row in await _db.select(_db.receipts).get()) row.id},
      _store.quickNoteMessages: <String>{for (final QuickNoteMessageRow row in await _db.select(_db.quickNoteMessages).get()) row.id},
      _store.budgetAlerts: CloudRows.alertsByDay(await _db.select(_db.budgetAlerts).get()).keys.toSet(),
    };
    final List<DocumentReference<Map<String, Object?>>> gone = <DocumentReference<Map<String, Object?>>>[
      for (final MapEntry<CollectionReference<Map<String, Object?>>, Set<String>> entry in kept.entries)
        for (final QueryDocumentSnapshot<Map<String, Object?>> doc in (await entry.key.get(server)).docs)
          if (!entry.value.contains(doc.id)) doc.reference,
    ];

    // Categories of a month: per month, against the device's own list for it.
    for (final QueryDocumentSnapshot<Map<String, Object?>> month in (await _store.months.get(server)).docs) {
      final Set<String> here = <String>{for (final MonthCategoryRow row in monthCategories) if (row.monthKey == month.id) row.id};

      for (final QueryDocumentSnapshot<Map<String, Object?>> doc in (await _store.monthCategories(month.id).get(server)).docs) {
        if (!here.contains(doc.id)) gone.add(doc.reference);
      }
    }
    for (int start = 0; start < gone.length; start += CloudWrite.batchLimit) {
      final WriteBatch batch = _store.db.batch();

      for (final DocumentReference<Map<String, Object?>> doc in gone.skip(start).take(CloudWrite.batchLimit)) {
        batch.delete(doc);
      }
      await batch.commit().timeout(commitTimeout);
    }

    return gone.length;
  }

  /// A database error quotes the row it refused, so only its type leaves here: no message text in a log.
  Future<void> _insertMessages(List<QuickNoteMessageRow> messages, InsertMode mode) async {
    try {
      await _db.batch((Batch batch) => batch.insertAll(_db.quickNoteMessages, messages, mode: mode));
    } catch (error, stackTrace) {
      // Logged by the caller.
      Error.throwWithStackTrace(NoteStoreException(error.runtimeType), stackTrace);
    }
  }

  static List<String?> _photoPaths(List<TransactionRow> rows) =>
      <String?>[for (final TransactionRow row in rows) ...<String?>[row.billPhotoPath, row.billThumbPath]];

  Future<List<T>> _rows<T>(CollectionReference<Map<String, Object?>> collection, T Function(String id, Map<String, Object?> data) read) async =>
      (await collection.get(const GetOptions(source: Source.server))).docs.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => read(doc.id, doc.data())).toList();
}
