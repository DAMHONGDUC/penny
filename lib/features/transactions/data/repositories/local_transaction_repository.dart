import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/utils/id_utils.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../domain/entities/transaction_record.dart';
import '../../domain/repositories/transaction_repository.dart';

final class LocalTransactionRepository implements TransactionRepository {
  const LocalTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<TransactionRecord>> watchMonth(String monthKey) {
    final SimpleSelectStatement<$LedgerTransactionsTable, TransactionRow> query = _db.select(_db.ledgerTransactions)
      ..where(($LedgerTransactionsTable t) => t.monthKey.equals(monthKey))
      ..orderBy(<OrderClauseGenerator<$LedgerTransactionsTable>>[
        ($LedgerTransactionsTable t) => OrderingTerm.desc(t.occurredAt),
        ($LedgerTransactionsTable t) => OrderingTerm.desc(t.createdAt),
      ]);

    return query.watch().map((List<TransactionRow> rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Wallet>> watchWallets() {
    final SimpleSelectStatement<$WalletsTable, WalletRow> query = _db.select(_db.wallets)
      ..orderBy(<OrderClauseGenerator<$WalletsTable>>[($WalletsTable w) => OrderingTerm.asc(w.sortOrder)]);

    return query.watch().map((List<WalletRow> rows) => rows.map((WalletRow row) => Wallet(id: row.id, name: row.name)).toList());
  }

  @override
  Future<String> add(TransactionDraft draft) async {
    final String id = IdUtils.newId();
    final DateTime now = DateTime.now();
    final Map<String, Object?> logData = <String, Object?>{
      'kind': draft.kind.name,
      'amount': draft.amount,
      'category': draft.categoryId,
      'wallet': draft.walletId,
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
              walletId: draft.walletId,
              note: Value<String>(draft.note),
              occurredAt: draft.occurredAt,
              createdAt: now,
              updatedAt: now,
            ),
          );
      AppLogger.info(LogFlow.transactions, 'add transaction', <String, Object?>{...logData, 'id': id});

      return id;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'add transaction failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final int deleted = await (_db.delete(_db.ledgerTransactions)..where(($LedgerTransactionsTable t) => t.id.equals(id))).go();

      AppLogger.info(LogFlow.transactions, 'delete transaction', <String, Object?>{'id': id, 'deleted': deleted});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'delete transaction failed', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  TransactionRecord _toDomain(TransactionRow row) => TransactionRecord(
        id: row.id,
        kind: CategoryKind.values.byName(row.kind),
        amount: row.amount,
        categoryId: row.categoryId,
        categoryName: row.categoryName,
        categoryIcon: row.categoryIcon,
        categoryRole: CategoryRole.values.byName(row.categoryRole),
        walletId: row.walletId,
        note: row.note,
        occurredAt: row.occurredAt,
      );
}
