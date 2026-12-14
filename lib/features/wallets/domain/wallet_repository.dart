import '../../transactions/domain/entities/transaction_record.dart';
import 'credit_card.dart';

/// Why a source could not be deleted.
enum WalletDeleteBlock { seeded, inUse }

/// Sources the user adds, and credit cards with their debt. Payments onto a card are transactions in the
/// "Trả nợ thẻ" category whose `toWalletId` is the card.
abstract interface class WalletRepository {
  /// Adds a source after the others; a credit card may start with what is owed on it. Returns its id.
  Future<String> add({required String name, required WalletKind kind, int? owed});

  /// Deletes a source the user added and nothing uses; otherwise says why not and keeps it.
  Future<WalletDeleteBlock?> delete(String id);

  /// "Cập nhật số dư": the card's debt is [owed] from now on; earlier spending and payments no longer move it.
  Future<void> setOwed(String cardId, int owed);

  /// Takes a source out of the pickers, or puts it back; it stays listed on Nguồn tiền either way.
  Future<void> setHidden(String id, {required bool hidden});

  /// Puts the sources in [orderedIds]' order everywhere they are listed or offered.
  Future<void> reorder(List<String> orderedIds);

  /// Every credit card with its debt now, in source order.
  Stream<List<CreditCard>> watchCards();
}
