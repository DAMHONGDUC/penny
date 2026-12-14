import '../../transactions/data/default_wallets.dart';
import '../../transactions/domain/entities/transaction_record.dart';

/// The three parts a list of sources is shown in, in this order: cash, then the bank and e-wallet accounts (any
/// ordinary source the user adds joins them), then the credit lines. A source moves only within its own part.
enum WalletGroup {
  cash,
  bank,
  credit;

  static WalletGroup of(Wallet wallet) => wallet.isCredit
      ? credit
      : wallet.id == DefaultWallets.cashId
          ? cash
          : bank;

  /// [wallets] split into their parts, each keeping its given order; a part with no source is left out.
  static List<List<Wallet>> split(List<Wallet> wallets) => <List<Wallet>>[
        for (final WalletGroup group in values)
          if (wallets.where((Wallet w) => of(w) == group).toList() case final List<Wallet> part when part.isNotEmpty) part,
      ];
}
