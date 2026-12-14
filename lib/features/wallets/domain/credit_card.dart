import '../../transactions/domain/entities/transaction_record.dart';

/// A credit card with what is owed on it now: the debt last set, plus paid spending on the card since, minus
/// "Trả nợ thẻ" payments onto it.
final class CreditCard {
  const CreditCard({required this.wallet, required this.owed});

  final Wallet wallet;
  final int owed;
}
