import '../domain/entities/transaction_record.dart';

/// A source seeded on first launch, with a fixed id.
final class DefaultWallet {
  const DefaultWallet(this.id, this.name, {this.kind = WalletKind.standard, this.markOf});

  final String id;
  final String name;
  final WalletKind kind;

  /// The seeded source whose bank or e-wallet mark this one shows: a credit line shows its bank's icon.
  final String? markOf;
}

/// The sources seeded on first launch, in their first order: cash, the bank and e-wallet accounts, then a credit
/// line for each, which a "Trả nợ thẻ" payment can go to (PLAN.md).
final class DefaultWallets {
  static const String cashId = 'cash';

  static const List<DefaultWallet> all = <DefaultWallet>[
    DefaultWallet(cashId, 'Tiền mặt'),
    DefaultWallet('vcb', 'Vietcombank'),
    DefaultWallet('vietinbank', 'VietinBank'),
    DefaultWallet('bidv', 'BIDV'),
    DefaultWallet('tcb', 'Techcombank'),
    DefaultWallet('momo', 'MoMo'),
    DefaultWallet('vcb_credit', 'Vietcombank Credit', kind: WalletKind.credit, markOf: 'vcb'),
    DefaultWallet('vietinbank_credit', 'VietinBank Credit', kind: WalletKind.credit, markOf: 'vietinbank'),
    DefaultWallet('bidv_credit', 'BIDV Credit', kind: WalletKind.credit, markOf: 'bidv'),
    DefaultWallet('tcb_credit', 'Techcombank Credit', kind: WalletKind.credit, markOf: 'tcb'),
    DefaultWallet('momo_later', 'MoMo Ví Trả Sau', kind: WalletKind.credit, markOf: 'momo'),
  ];

  /// A seeded source stays: the app's bank links and marks are keyed on these ids.
  static bool isSeeded(String id) => all.any((DefaultWallet wallet) => wallet.id == id);

  /// The id whose mark [id] shows: a seeded credit line shows its bank's; any other source its own.
  static String markId(String id) => all.where((DefaultWallet wallet) => wallet.id == id).firstOrNull?.markOf ?? id;
}
