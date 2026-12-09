import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/saved_qr.dart';

/// Fixed bills on the device. Saving is an upsert: add and edit share one path.
final class LocalSavedQrRepository {
  const LocalSavedQrRepository(this._db);

  static const String offsetSeparator = ',';

  final AppDatabase _db;

  Stream<List<SavedQr>> watchAll() => (_db.select(_db.savedQrs)
        ..orderBy(<OrderClauseGenerator<$SavedQrsTable>>[
          ($SavedQrsTable q) => OrderingTerm.desc(q.useCount),
          ($SavedQrsTable q) => OrderingTerm.asc(q.createdAt),
        ]))
      .watch()
      .map((List<SavedQrRow> rows) => rows.map(_toDomain).toList());

  Future<List<SavedQr>> all() async => (await _db.select(_db.savedQrs).get()).map(_toDomain).toList();

  Future<SavedQr?> get(String id) async {
    final SavedQrRow? row = await (_db.select(_db.savedQrs)..where(($SavedQrsTable q) => q.id.equals(id))).getSingleOrNull();

    return row == null ? null : _toDomain(row);
  }

  Future<void> save(SavedQr bill) async {
    final Map<String, Object?> logData = <String, Object?>{
      'id': bill.id,
      'bank': bill.bankBin,
      'repeat': bill.repeat.name,
      'dueDay': bill.dueDay,
      'amountMode': bill.amountMode.name,
    };

    try {
      await _db.into(_db.savedQrs).insertOnConflictUpdate(_toRow(bill));
      AppLogger.info(LogFlow.fixedBills, 'save', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'save failed', error, stackTrace, logData);
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final int deleted = await (_db.delete(_db.savedQrs)..where(($SavedQrsTable q) => q.id.equals(id))).go();

      AppLogger.info(LogFlow.fixedBills, 'delete', <String, Object?>{'id': id, 'deleted': deleted});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'delete failed', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  /// Marks [period] paid; with [amount], an `last`-mode bill remembers it for next time.
  Future<void> markPaid(String id, String period, {int? amount}) async {
    try {
      await _db.transaction(() async {
        final SavedQr? bill = await get(id);

        if (bill == null) return;
        final String? paid = bill.lastPaidPeriod;
        final String latest = paid != null && paid.compareTo(period) > 0 ? paid : period;

        await save(
          bill.copyWith(
            lastPaidPeriod: latest,
            useCount: bill.useCount + 1,
            amount: bill.amountMode == AmountMode.last && amount != null ? amount : null,
          ),
        );
      });
      AppLogger.info(LogFlow.fixedBills, 'mark paid', <String, Object?>{'id': id, 'period': period, 'amount': amount});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'mark paid failed', error, stackTrace, <String, Object?>{'id': id, 'period': period});
      rethrow;
    }
  }

  SavedQrsCompanion _toRow(SavedQr bill) => SavedQrsCompanion.insert(
        id: bill.id,
        name: bill.name,
        iconKey: bill.iconKey,
        payload: bill.payload,
        bankBin: bill.bankBin,
        accountNumber: bill.accountNumber,
        accountName: Value<String>(bill.accountName),
        amountMode: bill.amountMode.name,
        amount: Value<int?>(bill.amount),
        categoryId: bill.categoryId,
        walletId: bill.walletId,
        repeat: bill.repeat.name,
        dueDay: Value<int?>(bill.dueDay),
        dueDate: Value<DateTime?>(bill.dueDate),
        remindOffsets: Value<String>(bill.remindOffsets.join(offsetSeparator)),
        remindMinutes: Value<int>(bill.remindMinutes),
        remindOverdue: Value<bool>(bill.remindOverdue),
        lastPaidPeriod: Value<String?>(bill.lastPaidPeriod),
        useCount: Value<int>(bill.useCount),
        createdAt: bill.createdAt,
      );

  SavedQr _toDomain(SavedQrRow row) => SavedQr(
        id: row.id,
        name: row.name,
        iconKey: row.iconKey,
        payload: row.payload,
        bankBin: row.bankBin,
        accountNumber: row.accountNumber,
        accountName: row.accountName,
        amountMode: AmountMode.values.byName(row.amountMode),
        amount: row.amount,
        categoryId: row.categoryId,
        walletId: row.walletId,
        repeat: BillRepeat.values.byName(row.repeat),
        dueDay: row.dueDay,
        dueDate: row.dueDate,
        remindOffsets: row.remindOffsets.isEmpty ? const <int>[] : row.remindOffsets.split(offsetSeparator).map(int.parse).toList(),
        remindMinutes: row.remindMinutes,
        remindOverdue: row.remindOverdue,
        lastPaidPeriod: row.lastPaidPeriod,
        useCount: row.useCount,
        createdAt: row.createdAt,
      );
}
