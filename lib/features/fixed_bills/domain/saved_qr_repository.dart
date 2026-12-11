import 'saved_qr.dart';

/// Fixed bills. Saving is an upsert, so add and edit share one path. Cloud and local share this contract.
abstract interface class SavedQrRepository {
  /// Most used first, then oldest.
  Stream<List<SavedQr>> watchAll();

  Future<List<SavedQr>> all();

  Future<SavedQr?> get(String id);

  Future<void> save(SavedQr bill);

  Future<void> delete(String id);

  /// Marks [period] paid; with [amount], a `last`-mode bill remembers it for next time.
  Future<void> markPaid(String id, String period, {int? amount});
}
