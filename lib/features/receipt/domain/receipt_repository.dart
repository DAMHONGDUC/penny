import 'parsed_receipt.dart';

/// Receipts already used to confirm a payment, keyed `bank_code`. Cloud and local share this contract.
abstract interface class ReceiptRepository {
  /// The only intake so far; a share-sheet text receipt is recorded the same way.
  static const String photoSource = 'photo';

  Future<bool> used(String key);

  Future<void> record(ParsedReceipt receipt, {required String key, required String transactionId});
}
