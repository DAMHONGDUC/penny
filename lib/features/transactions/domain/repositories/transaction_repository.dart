import '../entities/transaction_place.dart';
import '../entities/transaction_record.dart';

abstract interface class TransactionRepository {
  /// Newest first, by when the money moved.
  Stream<List<TransactionRecord>> watchMonth(String monthKey);

  /// QR payments still waiting for "did you pay?", newest first, across months.
  /// Newest first, `[start, end)`, across months: the Transactions tab's day range.
  Stream<List<TransactionRecord>> watchBetween(DateTime start, DateTime end);

  Stream<List<TransactionRecord>> watchPending();


  /// Transactions that carry a bill photo, newest first.
  Stream<List<TransactionRecord>> watchWithBills();

  /// Everything with `occurredAt` in [start, end), oldest first.
  Future<List<TransactionRecord>> listBetween(DateTime start, DateTime end);

  Future<TransactionRecord?> get(String id);

  /// The newest transaction recorded for the fixed bill [savedQrId], if any.
  Future<TransactionRecord?> latestForBill(String savedQrId);

  Stream<List<Wallet>> watchWallets();

  Future<String> add(TransactionDraft draft);

  /// Rewrites every field the user can edit; status, bill photo and fixed bill stay as they are.
  Future<void> update(String id, TransactionDraft draft);

  /// Sets where it was made only while it has no place, so one the user typed is never replaced.
  Future<void> fillPlace(String id, TransactionPlace place);

  /// A pending QR payment the user said they made.
  Future<void> confirm(String id);

  Future<void> setBillPhoto(String id, {required String? photoPath, required String? thumbPath});

  Future<void> delete(String id);
}
