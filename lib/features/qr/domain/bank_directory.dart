/// A bank Penny can name and open.
final class BankApp {
  const BankApp({required this.bin, required this.name, this.walletId, this.vietQrAppId});

  final String bin;
  final String name;

  /// The default wallet for this bank, when Penny ships one.
  final String? walletId;

  /// Id for `dl.vietqr.io/pay?app=`; whether it prefills is the week 1 spike's open question.
  final String? vietQrAppId;
}

/// Known BINs; an unknown BIN still pays, it just shows the number.
final class BankDirectory {
  static const List<BankApp> all = <BankApp>[
    BankApp(bin: '970436', name: 'Vietcombank', walletId: 'vcb', vietQrAppId: 'vcb'),
    BankApp(bin: '970415', name: 'VietinBank', walletId: 'vietinbank', vietQrAppId: 'icb'),
    BankApp(bin: '971025', name: 'MoMo', walletId: 'momo', vietQrAppId: 'momo'),
    BankApp(bin: '970418', name: 'BIDV', vietQrAppId: 'bidv'),
    BankApp(bin: '970407', name: 'Techcombank', vietQrAppId: 'tcb'),
    BankApp(bin: '970422', name: 'MB Bank', vietQrAppId: 'mb'),
    BankApp(bin: '970416', name: 'ACB', vietQrAppId: 'acb'),
  ];

  static const String deeplinkBase = 'https://dl.vietqr.io/pay';

  static BankApp? byBin(String bin) => all.where((BankApp bank) => bank.bin == bin).firstOrNull;

  /// The wallet whose bank app the user pays with, by wallet id.
  static BankApp? byWallet(String walletId) => all.where((BankApp bank) => bank.walletId == walletId).firstOrNull;

  static Uri? deeplink(String walletId) {
    final String? appId = byWallet(walletId)?.vietQrAppId;

    return appId == null ? null : Uri.parse('$deeplinkBase?app=$appId');
  }
}
