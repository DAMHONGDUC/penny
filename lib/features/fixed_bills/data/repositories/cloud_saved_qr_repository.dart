import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firebase/cloud_write.dart';
import '../../../../core/firebase/user_store.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/saved_qr.dart';
import '../../domain/saved_qr_repository.dart';
import '../cloud/saved_qr_doc.dart';

/// Fixed bills in Firestore (cloud mode). Saving is a full `set`, so add and edit share one path.
final class CloudSavedQrRepository implements SavedQrRepository {
  const CloudSavedQrRepository(this._store);

  final UserStore _store;

  @override
  Stream<List<SavedQr>> watchAll() => _store.savedQrs.snapshots().map((QuerySnapshot<Map<String, Object?>> snapshot) => _ordered(snapshot.docs));

  @override
  Future<List<SavedQr>> all() async {
    try {
      return _ordered((await _store.savedQrs.get()).docs);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'all failed', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<SavedQr?> get(String id) async {
    try {
      final DocumentSnapshot<Map<String, Object?>> doc = await _store.savedQrs.doc(id).get();
      final Map<String, Object?>? data = doc.data();

      return data == null ? null : SavedQrDoc.read(doc.id, data);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'get failed', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  @override
  Future<void> save(SavedQr bill) async => CloudWrite.send(LogFlow.fixedBills, 'save', () => _store.savedQrs.doc(bill.id).set(SavedQrDoc.write(bill)), <String, Object?>{
        'id': bill.id,
        'bank': bill.bankBin,
        'repeat': bill.repeat.name,
        'dueDay': bill.dueDay,
        'amountMode': bill.amountMode.name,
      });

  @override
  Future<void> delete(String id) async => CloudWrite.send(LogFlow.fixedBills, 'delete', () => _store.savedQrs.doc(id).delete(), <String, Object?>{'id': id});

  @override
  Future<void> markPaid(String id, String period, {int? amount}) async {
    final SavedQr? bill = await get(id);

    if (bill == null) {
      AppLogger.warning(LogFlow.fixedBills, 'mark paid: no bill', <String, Object?>{'id': id, 'period': period});

      return;
    }
    await save(bill.paidFor(period, amount: amount));
    AppLogger.info(LogFlow.fixedBills, 'mark paid', <String, Object?>{'id': id, 'period': period, 'amount': amount});
  }

  /// Most used first, then oldest, as the local query orders.
  List<SavedQr> _ordered(List<QueryDocumentSnapshot<Map<String, Object?>>> docs) =>
      docs.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => SavedQrDoc.read(doc.id, doc.data())).toList()
        ..sort((SavedQr a, SavedQr b) {
          final int byUse = b.useCount.compareTo(a.useCount);

          return byUse != 0 ? byUse : a.createdAt.compareTo(b.createdAt);
        });
}
