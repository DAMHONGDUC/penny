/// Field names of a `users/{uid}/receipts/{id}` document: a receipt already used to confirm a payment.
abstract final class ReceiptDoc {
  static const String transactionId = 'transactionId';
  static const String amount = 'amount';
  static const String occurredAt = 'occurredAt';
  static const String source = 'source';
  static const String createdAt = 'createdAt';
}
