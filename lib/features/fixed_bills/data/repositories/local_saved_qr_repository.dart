import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../domain/saved_qr.dart';
import '../../domain/saved_qr_repository.dart';

/// Fixed bills on the device. Saving is an upsert: add and edit share one path.
final class LocalSavedQrRepository implements SavedQrRepository {
  const LocalSavedQrRepository(this._db);

  static const String offsetSeparator = ',';

  final AppDatabase _db;

  @override
  Stream<List<SavedQr>> watchAll() => (_db.select(_db.savedQrs)
        ..orderBy(<OrderClauseGenerator<$SavedQrsTable>>[
          ($SavedQrsTable q) => OrderingTerm(expression: q.sortOrder, nulls: NullsOrder.last),
          ($SavedQrsTable q) => OrderingTerm.desc(q.useCount),
          ($SavedQrsTable q) => OrderingTerm.asc(q.createdAt),
        ]))
      .watch()
      .map((List<SavedQrRow> rows) => rows.map(_toDomain).toList());

  @override
  Future<List<SavedQr>> all() async => (await _db.select(_db.savedQrs).get()).map(_toDomain).toList();

  @override
  Future<SavedQr?> get(String id) async {
    final SavedQrRow? row = await (_db.select(_db.savedQrs)..where(($SavedQrsTable q) => q.id.equals(id))).getSingleOrNull();

    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> save(SavedQr bill) async {
    final Map<String, Object?> logData = <String, Object?>{
      'id': bill.id,
      'repeat': bill.repeat.name,
      'dueDay': bill.dueDay,
      'amountMode': bill.amountMode.name,
    };

    try {
      await _db.into(_db.savedQrs).insertOnConflictUpdate(_toRow(bill));
      AppLogger.info(LogFlow.fixedBills, 'bill/save', 'fixed item saved', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'bill/save', 'could not save the fixed item', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final int deleted = await (_db.delete(_db.savedQrs)..where(($SavedQrsTable q) => q.id.equals(id))).go();

      AppLogger.info(LogFlow.fixedBills, 'bill/delete', 'fixed item deleted', <String, Object?>{'id': id, 'deleted': deleted});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'bill/delete', 'could not delete the fixed item', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  @override
  Future<void> reorder(List<String> orderedIds) async {
    final Map<String, Object?> logData = <String, Object?>{'count': orderedIds.length};

    try {
      await _db.transaction(() async {
        for (final (int index, String id) in orderedIds.indexed) {
          await (_db.update(_db.savedQrs)..where(($SavedQrsTable q) => q.id.equals(id))).write(SavedQrsCompanion(sortOrder: Value<int?>(index)));
        }
      });
      AppLogger.info(LogFlow.fixedBills, 'bill/reorder', 'fixed items reordered', logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'bill/reorder', 'could not reorder the fixed items', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> markPaid(String id, String period, {int? amount}) async {
    try {
      await _db.transaction(() async {
        final SavedQr? bill = await get(id);

        if (bill == null) return;
        await save(bill.paidFor(period, amount: amount));
      });
      AppLogger.info(LogFlow.fixedBills, 'payment/markPaid', 'fixed item marked paid for the period', <String, Object?>{'id': id, 'period': period, 'amount': amount});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'payment/markPaid', 'could not mark the fixed item paid', error, stackTrace, <String, Object?>{'id': id, 'period': period});
      rethrow;
    }
  }

  SavedQrsCompanion _toRow(SavedQr bill) => SavedQrsCompanion.insert(
        id: bill.id,
        kind: Value<String>(bill.kind.name),
        name: bill.name,
        description: Value<String>(bill.description),
        iconKey: bill.iconKey,
        payload: bill.payload,
        payeeName: Value<String>(bill.payeeName),
        amountMode: bill.amountMode.name,
        amount: Value<int?>(bill.amount),
        categoryId: bill.categoryId,
        walletId: bill.walletId,
        repeat: bill.repeat.name,
        dueDay: Value<int?>(bill.dueDay),
        dueDate: Value<DateTime?>(bill.dueDate),
        remindOn: Value<bool>(bill.remindOn),
        remindOffsets: Value<String>(bill.remindOffsets.join(offsetSeparator)),
        remindMinutes: Value<int>(bill.remindMinutes),
        remindOverdue: Value<bool>(bill.remindOverdue),
        lastPaidPeriod: Value<String?>(bill.lastPaidPeriod),
        useCount: Value<int>(bill.useCount),
        createdAt: bill.createdAt,
      );

  SavedQr _toDomain(SavedQrRow row) => SavedQr(
        id: row.id,
        kind: CategoryKind.values.asNameMap()[row.kind] ?? CategoryKind.expense,
        name: row.name,
        description: row.description,
        iconKey: row.iconKey,
        payload: row.payload,
        payeeName: row.payeeName,
        amountMode: AmountMode.values.byName(row.amountMode),
        amount: row.amount,
        categoryId: row.categoryId,
        walletId: row.walletId,
        repeat: BillRepeat.values.byName(row.repeat),
        dueDay: row.dueDay,
        dueDate: row.dueDate,
        remindOn: row.remindOn,
        remindOffsets: row.remindOffsets.isEmpty ? const <int>[] : row.remindOffsets.split(offsetSeparator).map(int.parse).toList(),
        remindMinutes: row.remindMinutes,
        remindOverdue: row.remindOverdue,
        lastPaidPeriod: row.lastPaidPeriod,
        useCount: row.useCount,
        createdAt: row.createdAt,
      );
}
