import 'saved_qr.dart';

/// Fixed bills. Saving is an upsert, so add and edit share one path. Cloud and local share this contract.
abstract interface class SavedQrRepository {
  /// In the order the user set; items never placed follow, most used first, then oldest.
  Stream<List<SavedQr>> watchAll();

  Future<List<SavedQr>> all();

  Future<SavedQr?> get(String id);

  Future<void> save(SavedQr bill);

  Future<void> delete(String id);

  /// Saves [orderedIds] as the order of their list, first to last.
  Future<void> reorder(List<String> orderedIds);

  /// Marks [period] paid; with [amount], a `last`-mode bill remembers it for next time.
  Future<void> markPaid(String id, String period, {int? amount});
}
