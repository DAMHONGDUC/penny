import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/utils/id_utils.dart';
import '../../transactions/data/default_wallets.dart';
import '../../transactions/data/repositories/local_transaction_repository.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../domain/credit_card.dart';
import '../domain/wallet_repository.dart';

/// Sources and credit cards on the device.
final class LocalWalletRepository implements WalletRepository {
  const LocalWalletRepository(this._db);

  final AppDatabase _db;

  /// A card's debt moves from when it was last set: paid transactions on it (spending, a refund back as income, or
  /// paying another card with it), less paid "Trả nợ thẻ" payments onto it. Never set counts from the start.
  static const String _cardsSql = '''
SELECT w.*,
  (SELECT COALESCE(SUM(CASE WHEN t.kind = 'income' THEN -t.amount ELSE t.amount END), 0) FROM ledger_transactions t
     WHERE t.wallet_id = w.id AND t.status = 'paid' AND t.occurred_at >= COALESCE(w.credit_owed_at, 0)) AS spent,
  (SELECT COALESCE(SUM(t.amount), 0) FROM ledger_transactions t
     WHERE t.to_wallet_id = w.id AND t.status = 'paid' AND t.occurred_at >= COALESCE(w.credit_owed_at, 0)) AS paid_in
FROM wallets w WHERE w.kind = 'credit' ORDER BY w.sort_order''';

  @override
  Future<String> add({required String name, required WalletKind kind, int? owed}) async {
    final String id = IdUtils.newId();
    final Map<String, Object?> logData = <String, Object?>{'id': id, 'kind': kind.name, 'owed': owed};

    try {
      final QueryRow last = await _db.customSelect('SELECT MAX(sort_order) AS last FROM wallets').getSingle();
      final bool credit = kind == WalletKind.credit;

      await _db.into(_db.wallets).insert(
            WalletsCompanion.insert(
              id: id,
              name: name,
              sortOrder: (last.read<int?>('last') ?? -1) + 1,
              kind: Value<String>(kind.name),
              creditOwed: Value<int?>(credit ? owed ?? 0 : null),
              creditOwedAt: Value<DateTime?>(credit ? DateTime.now() : null),
            ),
          );
      AppLogger.info(LogFlow.wallets, 'add', logData);

      return id;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'add failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<WalletDeleteBlock?> delete(String id) async {
    final Map<String, Object?> logData = <String, Object?>{'id': id};

    try {
      if (DefaultWallets.isSeeded(id)) return _blocked(WalletDeleteBlock.seeded, logData);
      final QueryRow uses = await _db.customSelect(
        'SELECT (SELECT COUNT(*) FROM ledger_transactions WHERE wallet_id = ? OR to_wallet_id = ?) + (SELECT COUNT(*) FROM saved_qrs WHERE wallet_id = ?) AS uses',
        variables: <Variable<Object>>[Variable<String>(id), Variable<String>(id), Variable<String>(id)],
      ).getSingle();

      if (uses.read<int>('uses') > 0) return _blocked(WalletDeleteBlock.inUse, logData);
      await (_db.delete(_db.wallets)..where(($WalletsTable w) => w.id.equals(id))).go();
      AppLogger.info(LogFlow.wallets, 'delete', logData);

      return null;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'delete failed', error, stackTrace, logData);
      rethrow;
    }
  }

  WalletDeleteBlock _blocked(WalletDeleteBlock block, Map<String, Object?> logData) {
    AppLogger.info(LogFlow.wallets, 'delete refused', <String, Object?>{...logData, 'why': block.name});

    return block;
  }

  @override
  Future<void> setOwed(String cardId, int owed) async {
    final Map<String, Object?> logData = <String, Object?>{'id': cardId, 'owed': owed};

    try {
      await (_db.update(_db.wallets)..where(($WalletsTable w) => w.id.equals(cardId)))
          .write(WalletsCompanion(creditOwed: Value<int?>(owed), creditOwedAt: Value<DateTime?>(DateTime.now())));
      AppLogger.info(LogFlow.wallets, 'set owed', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'set owed failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> setHidden(String id, {required bool hidden}) async {
    final Map<String, Object?> logData = <String, Object?>{'id': id, 'hidden': hidden};

    try {
      await (_db.update(_db.wallets)..where(($WalletsTable w) => w.id.equals(id))).write(WalletsCompanion(hidden: Value<bool>(hidden)));
      AppLogger.info(LogFlow.wallets, 'set hidden', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'set hidden failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> reorder(List<String> orderedIds) async {
    final Map<String, Object?> logData = <String, Object?>{'count': orderedIds.length};

    try {
      await _db.transaction(() async {
        for (final (int index, String id) in orderedIds.indexed) {
          await (_db.update(_db.wallets)..where(($WalletsTable w) => w.id.equals(id))).write(WalletsCompanion(sortOrder: Value<int>(index)));
        }
      });
      AppLogger.info(LogFlow.wallets, 'reorder', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'reorder failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Stream<List<CreditCard>> watchCards() => _db
      .customSelect(_cardsSql, readsFrom: <ResultSetImplementation<Object?, Object?>>{_db.wallets, _db.ledgerTransactions})
      .watch()
      .map(
        (List<QueryRow> rows) => <CreditCard>[
          for (final QueryRow row in rows)
            CreditCard(
              wallet: LocalTransactionRepository.walletOf(_db.wallets.map(row.data)),
              owed: (row.read<int?>('credit_owed') ?? 0) + row.read<int>('spent') - row.read<int>('paid_in'),
            ),
        ],
      );
}
