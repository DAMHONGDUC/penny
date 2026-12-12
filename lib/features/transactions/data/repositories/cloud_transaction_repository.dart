import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firebase/cloud_seed.dart';
import '../../../../core/firebase/cloud_write.dart';
import '../../../../core/firebase/user_store.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/utils/id_utils.dart';
import '../../domain/entities/transaction_record.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../cloud/transaction_doc.dart';

/// Transactions in Firestore (cloud mode). Queries filter on one field and sort here,
/// so no composite index is needed; a month is a few hundred documents.
final class CloudTransactionRepository implements TransactionRepository {
  const CloudTransactionRepository(this._store);

  final UserStore _store;

  CollectionReference<Map<String, Object?>> get _all => _store.transactions;

  @override
  Stream<List<TransactionRecord>> watchMonth(String monthKey) => _newestFirst(_all.where(TransactionDoc.monthKey, isEqualTo: monthKey));

  @override
  Stream<List<TransactionRecord>> watchBetween(DateTime start, DateTime end) => _newestFirst(_range(start, end));

  @override
  Stream<List<TransactionRecord>> watchPending() => _newestFirst(_all.where(TransactionDoc.status, isEqualTo: TransactionStatus.pending.name));

  @override
  Stream<List<TransactionRecord>> watchWithBills() => _newestFirst(_all.where(TransactionDoc.billPhotoPath, isNull: false));

  @override
  Future<List<TransactionRecord>> listBetween(DateTime start, DateTime end) async {
    try {
      final QuerySnapshot<Map<String, Object?>> snapshot = await _range(start, end).orderBy(TransactionDoc.occurredAt).get();

      return snapshot.docs.map(_read).toList();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'list between failed', error, stackTrace, <String, Object?>{'start': start, 'end': end});
      rethrow;
    }
  }

  @override
  Future<TransactionRecord?> get(String id) async {
    try {
      final DocumentSnapshot<Map<String, Object?>> doc = await _all.doc(id).get();
      final Map<String, Object?>? data = doc.data();

      return data == null ? null : TransactionDoc.read(doc.id, data);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'get transaction failed', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }

  @override
  Stream<List<Wallet>> watchWallets() => _store.wallets.orderBy(CloudSeed.walletOrder).snapshots().map(
        (QuerySnapshot<Map<String, Object?>> snapshot) => snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, Object?>> doc) => Wallet(id: doc.id, name: doc.data()[CloudSeed.walletName] as String? ?? doc.id))
            .toList(),
      );

  @override
  Future<String> add(TransactionDraft draft) async {
    final String id = IdUtils.newId();

    CloudWrite.send(LogFlow.transactions, 'add transaction', () => _all.doc(id).set(TransactionDoc.create(draft, DateTime.now())), <String, Object?>{
      'id': id,
      'kind': draft.kind.name,
      'amount': draft.amount,
      'category': draft.categoryId,
      'status': draft.status.name,
      'savedQr': draft.savedQrId,
    });

    return id;
  }

  @override
  Future<void> update(String id, TransactionDraft draft) async =>
      CloudWrite.send(LogFlow.transactions, 'update transaction', () => _all.doc(id).update(TransactionDoc.editable(draft, DateTime.now())), <String, Object?>{'id': id});

  @override
  Future<void> confirm(String id) async {
    final DateTime now = DateTime.now();

    CloudWrite.send(
      LogFlow.transactions,
      'confirm transaction',
      () => _all.doc(id).update(<String, Object?>{
        TransactionDoc.status: TransactionStatus.paid.name,
        TransactionDoc.paidAt: CloudTime.write(now),
        TransactionDoc.updatedAt: CloudTime.write(now),
      }),
      <String, Object?>{'id': id},
    );
  }

  @override
  Future<void> setBillPhoto(String id, {required String? photoPath, required String? thumbPath}) async => CloudWrite.send(
        LogFlow.transactions,
        'set bill photo',
        () => _all.doc(id).update(<String, Object?>{
          TransactionDoc.billPhotoPath: photoPath,
          TransactionDoc.billThumbPath: thumbPath,
          TransactionDoc.updatedAt: CloudTime.write(DateTime.now()),
        }),
        <String, Object?>{'id': id, 'photo': photoPath != null},
      );

  @override
  Future<void> delete(String id) async => CloudWrite.send(LogFlow.transactions, 'delete transaction', () => _all.doc(id).delete(), <String, Object?>{'id': id});

  Query<Map<String, Object?>> _range(DateTime start, DateTime end) => _all
      .where(TransactionDoc.occurredAt, isGreaterThanOrEqualTo: CloudTime.write(start))
      .where(TransactionDoc.occurredAt, isLessThan: CloudTime.write(end));

  Stream<List<TransactionRecord>> _newestFirst(Query<Map<String, Object?>> query) => query.snapshots().map((QuerySnapshot<Map<String, Object?>> snapshot) {
        final List<QueryDocumentSnapshot<Map<String, Object?>>> docs = snapshot.docs.toList()
          ..sort((QueryDocumentSnapshot<Map<String, Object?>> a, QueryDocumentSnapshot<Map<String, Object?>> b) {
            final int byTime = TransactionDoc.occurredOf(b.data()).compareTo(TransactionDoc.occurredOf(a.data()));

            return byTime != 0 ? byTime : TransactionDoc.createdOf(b.data()).compareTo(TransactionDoc.createdOf(a.data()));
          });

        return docs.map(_read).toList();
      });

  TransactionRecord _read(QueryDocumentSnapshot<Map<String, Object?>> doc) => TransactionDoc.read(doc.id, doc.data());
}
