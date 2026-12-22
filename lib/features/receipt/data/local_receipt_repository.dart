import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/parsed_receipt.dart';
import '../domain/receipt_repository.dart';

/// The used-receipts table; a second write of one key overwrites the same row.
final class LocalReceiptRepository implements ReceiptRepository {
  const LocalReceiptRepository(this._db);

  final AppDatabase _db;

  @override
  Future<bool> used(String key) async {
    final ReceiptRow? row = await (_db.select(_db.receipts)..where(($ReceiptsTable r) => r.id.equals(key))).getSingleOrNull();

    return row != null;
  }

  @override
  Future<void> record(ParsedReceipt receipt, {required String key, required String transactionId}) async {
    try {
      await _db.into(_db.receipts).insertOnConflictUpdate(
            ReceiptsCompanion.insert(
              id: key,
              transactionId: transactionId,
              amount: receipt.amount ?? 0,
              occurredAt: Value<DateTime?>(receipt.time),
              source: ReceiptRepository.photoSource,
              createdAt: DateTime.now(),
            ),
          );
      AppLogger.info(LogFlow.receipts, 'receipt/record', 'receipt linked to its transaction', <String, Object?>{'key': key, 'transaction': transactionId});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.receipts, 'receipt/record', 'could not link the receipt to its transaction', error, stackTrace, <String, Object?>{'key': key});
      rethrow;
    }
  }
}
