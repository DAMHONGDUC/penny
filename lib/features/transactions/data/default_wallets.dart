import '../../../core/l10n/seed_l10n.dart';
import '../../qr/domain/bank_directory.dart';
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

/// The sources seeded on first launch, in their first order: cash, the common bank and e-wallet accounts and a credit
/// line for each, which a card payment can go to. Then every other bank in [BankDirectory] with its credit line.
final class DefaultWallets {
  static const String cashId = 'cash';

  /// The credit line seeded for a bank source.
  static String creditIdOf(String bankWalletId) => '${bankWalletId}_credit';

  static final List<DefaultWallet> _common = <DefaultWallet>[
    DefaultWallet(cashId, SeedL10n.text.seedWalletCash),
    const DefaultWallet('vcb', 'Vietcombank'),
    const DefaultWallet('vietinbank', 'VietinBank'),
    const DefaultWallet('bidv', 'BIDV'),
    const DefaultWallet('tcb', 'Techcombank'),
    const DefaultWallet('momo', 'MoMo'),
    const DefaultWallet('vcb_credit', 'Vietcombank Credit', kind: WalletKind.credit, markOf: 'vcb'),
    const DefaultWallet('vietinbank_credit', 'VietinBank Credit', kind: WalletKind.credit, markOf: 'vietinbank'),
    const DefaultWallet('bidv_credit', 'BIDV Credit', kind: WalletKind.credit, markOf: 'bidv'),
    const DefaultWallet('tcb_credit', 'Techcombank Credit', kind: WalletKind.credit, markOf: 'tcb'),
    DefaultWallet('momo_later', SeedL10n.text.seedWalletMomoLater, kind: WalletKind.credit, markOf: 'momo'),
  ];

  /// The banks [_common] leaves out, in [BankDirectory.all]'s order.
  static final List<BankApp> _otherBanks = <BankApp>[
    for (final BankApp bank in BankDirectory.all)
      if (bank.walletId case final String id when !_common.any((DefaultWallet w) => w.id == id)) bank,
  ];

  static final List<DefaultWallet> all = <DefaultWallet>[
    ..._common,
    for (final BankApp bank in _otherBanks) DefaultWallet(bank.walletId!, bank.name),
    for (final BankApp bank in _otherBanks)
      if (!BankDirectory.eWallets.contains(bank.bin))
        DefaultWallet(creditIdOf(bank.walletId!), '${bank.name} Credit', kind: WalletKind.credit, markOf: bank.walletId),
  ];

  /// A seeded source stays: the app's bank links and marks are keyed on these ids.
  static bool isSeeded(String id) => all.any((DefaultWallet wallet) => wallet.id == id);

  /// The id whose mark [id] shows: a seeded credit line shows its bank's; any other source its own.
  static String markId(String id) => all.where((DefaultWallet wallet) => wallet.id == id).firstOrNull?.markOf ?? id;
}
