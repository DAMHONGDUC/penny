import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/utils/id_utils.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../domain/entities/transaction_place.dart';
import '../../domain/entities/transaction_record.dart';
import '../../domain/repositories/transaction_repository.dart';

final class LocalTransactionRepository implements TransactionRepository {
  const LocalTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<TransactionRecord>> watchMonth(String monthKey) =>
      _newestFirst(($LedgerTransactionsTable t) => t.monthKey.equals(monthKey)).watch().map(_toDomainList);

  @override
  Stream<List<TransactionRecord>> watchBetween(DateTime start, DateTime end) =>
      _newestFirst(($LedgerTransactionsTable t) => t.occurredAt.isBiggerOrEqualValue(start) & t.occurredAt.isSmallerThanValue(end)).watch().map(_toDomainList);

  @override
  Stream<List<TransactionRecord>> watchPending() =>
      _newestFirst(($LedgerTransactionsTable t) => t.status.equals(TransactionStatus.pending.name)).watch().map(_toDomainList);

  @override
  Stream<List<TransactionRecord>> watchWithBills() => _newestFirst(($LedgerTransactionsTable t) => t.billPhotoPath.isNotNull()).watch().map(_toDomainList);

  @override
  Future<List<TransactionRecord>> listBetween(DateTime start, DateTime end) async {
    final SimpleSelectStatement<$LedgerTransactionsTable, TransactionRow> query = _db.select(_db.ledgerTransactions)
      ..where(($LedgerTransactionsTable t) => t.occurredAt.isBiggerOrEqualValue(start) & t.occurredAt.isSmallerThanValue(end))
      ..orderBy(<OrderClauseGenerator<$LedgerTransactionsTable>>[($LedgerTransactionsTable t) => OrderingTerm.asc(t.occurredAt)]);

    return _toDomainList(await query.get());
  }

  @override
  Future<TransactionRecord?> get(String id) async {
    final TransactionRow? row = await (_db.select(_db.ledgerTransactions)..where(($LedgerTransactionsTable t) => t.id.equals(id))).getSingleOrNull();

    return row == null ? null : _toDomain(row);
  }

  @override
  Future<TransactionRecord?> latestForBill(String savedQrId) async {
    final TransactionRow? row = await (_newestFirst(($LedgerTransactionsTable t) => t.savedQrId.equals(savedQrId))..limit(1)).getSingleOrNull();

    return row == null ? null : _toDomain(row);
  }

  @override
  Stream<List<Wallet>> watchWallets() {
    final SimpleSelectStatement<$WalletsTable, WalletRow> query = _db.select(_db.wallets)
      ..orderBy(<OrderClauseGenerator<$WalletsTable>>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)]);

    return query.watch().map((List<WalletRow> rows) => rows.map(walletOf).toList());
  }

  static Wallet walletOf(WalletRow row) => Wallet(
        id: row.id,
        name: row.name,
        sortOrder: row.sortOrder,
        kind: WalletKind.values.asNameMap()[row.kind] ?? WalletKind.standard,
        creditOwed: row.creditOwed,
        creditOwedAt: row.creditOwedAt,
        hidden: row.hidden,
      );

  @override
  Future<String> add(TransactionDraft draft) async {
    final String id = IdUtils.newId();
    final DateTime now = DateTime.now();
    final Map<String, Object?> logData = <String, Object?>{
      'kind': draft.kind.name,
      'amount': draft.amount,
      'category': draft.categoryId,
      'wallet': draft.walletId,
      'status': draft.status.name,
      'savedQr': draft.savedQrId,
    };

    try {
      await _db.into(_db.ledgerTransactions).insert(
            LedgerTransactionsCompanion.insert(
              id: id,
              monthKey: MonthUtils.keyOf(draft.occurredAt),
              kind: draft.kind.name,
              amount: draft.amount,
              categoryId: draft.categoryId,
              categoryName: draft.categoryName,
              categoryIcon: draft.categoryIcon,
              categoryRole: draft.categoryRole.name,
              categoryTone: Value<int?>(draft.categoryTone),
              walletId: draft.walletId,
              note: Value<String>(draft.note),
              title: Value<String>(draft.title),
              occurredAt: draft.occurredAt,
              createdAt: now,
              updatedAt: now,
              status: Value<String>(draft.status.name),
              savedQrId: Value<String?>(draft.savedQrId),
              platformId: Value<String?>(draft.platformId),
              placeName: Value<String?>(draft.place?.name),
              latitude: Value<double?>(draft.place?.latitude),
              longitude: Value<double?>(draft.place?.longitude),
            ),
          );
      AppLogger.info(LogFlow.transactions, 'transaction/add', 'transaction added', <String, Object?>{...logData, 'id': id});

      return id;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'transaction/add', 'could not add the transaction', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> update(String id, TransactionDraft draft) => _update(
        id,
        'update',
        'transaction updated',
        LedgerTransactionsCompanion(
          monthKey: Value<String>(MonthUtils.keyOf(draft.occurredAt)),
          kind: Value<String>(draft.kind.name),
          amount: Value<int>(draft.amount),
          categoryId: Value<String>(draft.categoryId),
          categoryName: Value<String>(draft.categoryName),
          categoryIcon: Value<String>(draft.categoryIcon),
          categoryRole: Value<String>(draft.categoryRole.name),
          categoryTone: Value<int?>(draft.categoryTone),
          walletId: Value<String>(draft.walletId),
          note: Value<String>(draft.note),
          title: Value<String>(draft.title),
          platformId: Value<String?>(draft.platformId),
          placeName: Value<String?>(draft.place?.name),
          latitude: Value<double?>(draft.place?.latitude),
          longitude: Value<double?>(draft.place?.longitude),
          occurredAt: Value<DateTime>(draft.occurredAt),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );

  @override
  Future<void> fillPlace(String id, TransactionPlace place) => _update(
        id,
        'fillPlace',
        'place of the transaction noted',
        LedgerTransactionsCompanion(
          placeName: Value<String?>(place.name),
          latitude: Value<double?>(place.latitude),
          longitude: Value<double?>(place.longitude),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
        where: ($LedgerTransactionsTable t) => t.placeName.isNull(),
      );

  @override
  Future<void> confirm(String id) => _update(
        id,
        'confirm',
        'transaction marked paid',
        LedgerTransactionsCompanion(status: Value<String>(TransactionStatus.paid.name), updatedAt: Value<DateTime>(DateTime.now())),
      );

  @override
  Future<void> setBillPhoto(String id, {required String? photoPath, required String? thumbPath}) => _update(
        id,
        'setBillPhoto',
        'bill photo of the transaction changed',
        LedgerTransactionsCompanion(
          billPhotoPath: Value<String?>(photoPath),
          billThumbPath: Value<String?>(thumbPath),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );

  @override
  Future<void> delete(String id) async {
    try {
      final int deleted = await (_db.delete(_db.ledgerTransactions)..where(($LedgerTransactionsTable t) => t.id.equals(id))).go();

      AppLogger.info(LogFlow.transactions, 'transaction/delete', 'transaction deleted', <String, Object?>{'id': id, 'deleted': deleted});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'transaction/delete', 'could not delete the transaction', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  Future<void> _update(String id, String action, String message, LedgerTransactionsCompanion changes, {Expression<bool> Function($LedgerTransactionsTable t)? where}) async {
    try {
      final int updated = await (_db.update(_db.ledgerTransactions)..where(($LedgerTransactionsTable t) => where == null ? t.id.equals(id) : t.id.equals(id) & where(t))).write(changes);

      AppLogger.info(LogFlow.transactions, 'transaction/$action', message, <String, Object?>{'id': id, 'updated': updated});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'transaction/$action', 'could not save the change to the transaction', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  SimpleSelectStatement<$LedgerTransactionsTable, TransactionRow> _newestFirst(Expression<bool> Function($LedgerTransactionsTable) filter) =>
      _db.select(_db.ledgerTransactions)
        ..where(filter)
        ..orderBy(<OrderClauseGenerator<$LedgerTransactionsTable>>[
          ($LedgerTransactionsTable t) => OrderingTerm.desc(t.occurredAt),
          ($LedgerTransactionsTable t) => OrderingTerm.desc(t.createdAt),
        ]);

  List<TransactionRecord> _toDomainList(List<TransactionRow> rows) => rows.map(_toDomain).toList();

  TransactionRecord _toDomain(TransactionRow row) => TransactionRecord(
        id: row.id,
        kind: CategoryKind.values.byName(row.kind),
        amount: row.amount,
        categoryId: row.categoryId,
        categoryName: row.categoryName,
        categoryIcon: row.categoryIcon,
        // An older backup or cloud copy may still name the removed card payment role: it reads as spending.
        categoryRole: CategoryRole.values.asNameMap()[row.categoryRole] ?? CategoryRole.spending,
        walletId: row.walletId,
        note: row.note,
        title: row.title,
        occurredAt: row.occurredAt,
        status: TransactionStatus.values.byName(row.status),
        savedQrId: row.savedQrId,
        categoryTone: row.categoryTone,
        billPhotoPath: row.billPhotoPath,
        billThumbPath: row.billThumbPath,
        platformId: row.platformId,
        place: TransactionPlace.of(row.placeName, row.latitude, row.longitude),
      );
}
