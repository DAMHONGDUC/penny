import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/parsed_receipt.dart';
import '../domain/receipt_repository.dart';

/// `receipts/{bank_code}` in Firestore (cloud mode); the id is the receipt key, so a second write overwrites.
final class CloudReceiptRepository implements ReceiptRepository {
  const CloudReceiptRepository(this._store);

  static const String transactionId = 'transactionId';
  static const String amount = 'amount';
  static const String occurredAt = 'occurredAt';
  static const String source = 'source';
  static const String createdAt = 'createdAt';

  final UserStore _store;

  @override
  Future<bool> used(String key) async {
    try {
      return (await _store.receipts.doc(key).get()).exists;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.receipts, 'receipt lookup failed', error, stackTrace, <String, Object?>{'key': key});
      rethrow;
    }
  }

  @override
  Future<void> record(ParsedReceipt receipt, {required String key, required String transactionId}) async => CloudWrite.send(
        LogFlow.receipts,
        'receipt recorded',
        () => _store.receipts.doc(key).set(<String, Object?>{
          CloudReceiptRepository.transactionId: transactionId,
          amount: receipt.amount ?? 0,
          occurredAt: CloudTime.write(receipt.time),
          source: ReceiptRepository.photoSource,
          createdAt: CloudTime.write(DateTime.now()),
        }),
        <String, Object?>{'key': key, 'transaction': transactionId},
      );
}
