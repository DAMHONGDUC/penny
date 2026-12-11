/// What a bank receipt says, as far as the text could be read.
final class ParsedReceipt {
  const ParsedReceipt({required this.bank, this.amount, this.time, this.code});

  /// `vcb`, `tcb`, `mb`, or `bank` when the app is not recognised.
  final String bank;
  final int? amount;

  /// The time printed on the receipt.
  final DateTime? time;

  /// The bank's transaction code.
  final String? code;

  /// The dedupe key (`bankKey_txId`, PLAN.md §1.1 #5); null without a code.
  String? get key {
    final String? id = code;

    return id == null ? null : '${bank}_$id';
  }
}
