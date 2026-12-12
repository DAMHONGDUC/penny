/// The category last used for a payee, offered on the next payment to them.
final class RememberedPayee {
  const RememberedPayee({required this.categoryId, required this.displayName});

  final String categoryId;
  final String displayName;
}

/// Payee → category memory, keyed `bin_account`. Cloud and local implementations share this contract.
abstract interface class MerchantRepository {
  Future<RememberedPayee?> lookup(String merchantKey);

  /// Never throws: a lost suggestion is not worth failing the payment over.
  Future<void> remember(String merchantKey, {required String categoryId, required String displayName});
}
