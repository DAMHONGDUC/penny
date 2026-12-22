import '../../qr/domain/bank_directory.dart';
import '../../transactions/data/default_wallets.dart';
import '../../transactions/domain/entities/transaction_record.dart';

/// The two tabs a list of sources is switched between, in this order.
enum WalletTab {
  /// Every source money is paid from: cash, the e-wallets, the sources the user adds and the bank accounts.
  account,

  /// The credit lines.
  credit;

  static WalletTab of(Wallet wallet) => wallet.isCredit ? credit : account;
}

/// The parts a list of sources is shown in, in this order: cash, then the e-wallets and the sources the user adds,
/// then the bank accounts, then the credit lines. A source moves only within its own part.
enum WalletGroup {
  cash,
  wallet,
  bank,
  credit;

  static WalletGroup of(Wallet wallet) {
    if (wallet.isCredit) return credit;
    if (wallet.id == DefaultWallets.cashId) return cash;
    final BankApp? bank = BankDirectory.byWallet(wallet.id);

    return bank != null && !BankDirectory.eWallets.contains(bank.bin) ? WalletGroup.bank : WalletGroup.wallet;
  }

  /// The sources a picker offers: every shown one, and any of [keep] (the one in use) even if it is hidden.
  static List<Wallet> offered(List<Wallet> wallets, {Iterable<String?> keep = const <String?>[]}) =>
      wallets.where((Wallet w) => !w.hidden || keep.contains(w.id)).toList();

  /// The source a picker starts on: [preferred] when [offered] has it, then [orElse], else the first offered; '' when none is.
  static String pickDefault(List<Wallet> offered, String? preferred, {String? orElse}) => switch (<String?>[preferred, orElse]
      .where((String? id) => offered.any((Wallet w) => w.id == id))
      .firstOrNull) {
    final String id => id,
    null => offered.firstOrNull?.id ?? '',
  };

  /// [wallets] split into their parts, each keeping its given order; a part with no source is left out.
  static List<List<Wallet>> split(List<Wallet> wallets) => <List<Wallet>>[
        for (final WalletGroup group in values)
          if (wallets.where((Wallet w) => of(w) == group).toList() case final List<Wallet> part when part.isNotEmpty) part,
      ];
}
