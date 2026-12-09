import '../entities/transaction_record.dart';

abstract interface class TransactionRepository {
  /// Newest first, by when the money moved.
  Stream<List<TransactionRecord>> watchMonth(String monthKey);

  Stream<List<Wallet>> watchWallets();

  Future<String> add(TransactionDraft draft);

  Future<void> delete(String id);
}
