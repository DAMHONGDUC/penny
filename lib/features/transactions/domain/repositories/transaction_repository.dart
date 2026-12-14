import '../entities/transaction_record.dart';

abstract interface class TransactionRepository {
  /// Newest first, by when the money moved.
  Stream<List<TransactionRecord>> watchMonth(String monthKey);

  /// QR payments still waiting for "did you pay?", newest first, across months.
  /// Newest first, `[start, end)`, across months: the Transactions tab's day range.
  Stream<List<TransactionRecord>> watchBetween(DateTime start, DateTime end);

  Stream<List<TransactionRecord>> watchPending();

  /// Payments onto the credit card [cardId], newest first.
  Stream<List<TransactionRecord>> watchCardPayments(String cardId);

  /// Transactions that carry a bill photo, newest first.
  Stream<List<TransactionRecord>> watchWithBills();

  /// Everything with `occurredAt` in [start, end), oldest first.
  Future<List<TransactionRecord>> listBetween(DateTime start, DateTime end);

  Future<TransactionRecord?> get(String id);

  Stream<List<Wallet>> watchWallets();

  Future<String> add(TransactionDraft draft);

  /// Rewrites every field the user can edit; status, bill photo and fixed bill stay as they are.
  Future<void> update(String id, TransactionDraft draft);

  /// A pending QR payment the user said they made.
  Future<void> confirm(String id);

  Future<void> setBillPhoto(String id, {required String? photoPath, required String? thumbPath});

  Future<void> delete(String id);
}
