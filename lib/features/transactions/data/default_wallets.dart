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

/// The sources seeded on first launch, in their first order: cash, the bank and e-wallet accounts Penny ships, then the
/// credit lines.
final class DefaultWallets {
  static const String cashId = 'cash';

  static const String _creditSuffix = '_credit';

  /// The credit line seeded for a bank source.
  static String creditIdOf(String bankWalletId) => '$bankWalletId$_creditSuffix';

  static final List<DefaultWallet> all = <DefaultWallet>[
    DefaultWallet(cashId, SeedL10n.text.seedWalletCash),
    const DefaultWallet('vcb', 'Vietcombank'),
    const DefaultWallet('vietinbank', 'VietinBank'),
    const DefaultWallet('momo', 'MoMo'),
    const DefaultWallet('vietinbank_credit', 'VietinBank Credit', kind: WalletKind.credit, markOf: 'vietinbank'),
    DefaultWallet('momo_later', SeedL10n.text.seedWalletMomoLater, kind: WalletKind.credit, markOf: 'momo'),
  ];

  /// Sources earlier versions seeded and this one drops: every other bank in [BankDirectory] and its credit line.
  static final Set<String> retired = <String>{
    for (final BankApp bank in BankDirectory.all)
      if (bank.walletId case final String id) ...<String>[id, creditIdOf(id)],
  }.difference(all.map((DefaultWallet w) => w.id).toSet());

  /// A seeded source stays: the app's bank links and marks are keyed on these ids.
  static bool isSeeded(String id) => all.any((DefaultWallet wallet) => wallet.id == id);

  /// The id whose mark [id] shows: a seeded credit line shows its bank's, and so does a retired one still in use.
  static String markId(String id) =>
      all.where((DefaultWallet wallet) => wallet.id == id).firstOrNull?.markOf ??
      (retired.contains(id) && id.endsWith(_creditSuffix) ? id.substring(0, id.length - _creditSuffix.length) : id);
}
