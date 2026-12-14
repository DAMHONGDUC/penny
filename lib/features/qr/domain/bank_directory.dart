/// A bank Penny can name and open.
final class BankApp {
  const BankApp({required this.bin, required this.name, this.walletId, this.appLink});

  final String bin;
  final String name;

  /// The default wallet for this bank, when Penny ships one.
  final String? walletId;

  /// The bank app's own URL scheme link, opened straight into the app.
  /// The same scheme on iOS and Android.
  final String? appLink;

  /// The bank's app icon from the App Store, or null when it has no app (the plain bank icon shows then).
  String? get logoAsset => BankDirectory.noApp.contains(bin) ? null : '${BankDirectory.logoFolder}$bin.png';
}

/// Banks by BIN, for bank transfer codes; an unknown BIN still pays, it just shows the number.
final class BankDirectory {
  /// Where the bank app icons live, named by BIN: each bank's own App Store icon (160 px).
  static const String logoFolder = 'assets/banks/';

  /// Banks with no app of their own on the App Store (Ubank closed its app).
  static const Set<String> noApp = <String>{'546035'};

  static const List<BankApp> all = <BankApp>[
    BankApp(bin: '970436', name: 'Vietcombank', walletId: 'vcb', appLink: 'vietcombankmobile://'),
    BankApp(bin: '970415', name: 'VietinBank', walletId: 'vietinbank', appLink: 'vietinbankipay://'),
    BankApp(bin: '971025', name: 'MoMo', walletId: 'momo', appLink: 'momo://'),
    BankApp(bin: '970418', name: 'BIDV', walletId: 'bidv', appLink: 'bidv.smartbanking.partner://payment'),
    BankApp(bin: '970407', name: 'Techcombank', walletId: 'tcb', appLink: 'tcb://applink'),
    BankApp(bin: '970422', name: 'MB Bank', appLink: 'mbbank://'),
    BankApp(bin: '970416', name: 'ACB', appLink: 'acbone://'),
    // Named only, so the confirm screen can say who receives the money; Penny has no wallet or app link for them yet.
    BankApp(bin: '970405', name: 'Agribank'),
    BankApp(bin: '970432', name: 'VPBank'),
    BankApp(bin: '970423', name: 'TPBank'),
    BankApp(bin: '970403', name: 'Sacombank'),
    BankApp(bin: '970437', name: 'HDBank'),
    BankApp(bin: '970441', name: 'VIB'),
    BankApp(bin: '970443', name: 'SHB'),
    BankApp(bin: '970431', name: 'Eximbank'),
    BankApp(bin: '970426', name: 'MSB'),
    BankApp(bin: '970448', name: 'OCB'),
    BankApp(bin: '970440', name: 'SeABank'),
    BankApp(bin: '970449', name: 'LPBank'),
    BankApp(bin: '970454', name: 'BVBank'),
    BankApp(bin: '970429', name: 'SCB'),
    BankApp(bin: '970409', name: 'Bac A Bank'),
    BankApp(bin: '970412', name: 'PVcomBank'),
    BankApp(bin: '970419', name: 'NCB'),
    BankApp(bin: '970425', name: 'ABBANK'),
    BankApp(bin: '970427', name: 'VietABank'),
    BankApp(bin: '970428', name: 'Nam A Bank'),
    BankApp(bin: '970430', name: 'PGBank'),
    BankApp(bin: '970433', name: 'Vietbank'),
    BankApp(bin: '970438', name: 'BaoViet Bank'),
    BankApp(bin: '970452', name: 'KienlongBank'),
    BankApp(bin: '970400', name: 'Saigonbank'),
    BankApp(bin: '970406', name: 'DongA Bank'),
    BankApp(bin: '970408', name: 'GPBank'),
    BankApp(bin: '970424', name: 'Shinhan Bank'),
    BankApp(bin: '970457', name: 'Woori Bank'),
    BankApp(bin: '970458', name: 'UOB'),
    BankApp(bin: '970410', name: 'Standard Chartered'),
    BankApp(bin: '458761', name: 'HSBC'),
    BankApp(bin: '546034', name: 'CAKE'),
    BankApp(bin: '546035', name: 'Ubank'),
    BankApp(bin: '963388', name: 'Timo'),
    BankApp(bin: '971005', name: 'Viettel Money'),
    BankApp(bin: '971011', name: 'VNPT Money'),
  ];

  /// Null for a code with no bank (not a bank transfer) or a BIN Penny does not know.
  static BankApp? byBin(String? bin) => bin == null ? null : all.where((BankApp bank) => bank.bin == bin).firstOrNull;

  /// The wallet whose bank app the user pays with, by wallet id.
  static BankApp? byWallet(String walletId) => all.where((BankApp bank) => bank.walletId == walletId).firstOrNull;

  /// The bank app's own link: opens the app itself, never a web page in between.
  static Uri? deeplink(String walletId) {
    final String? link = byWallet(walletId)?.appLink;

    return link == null ? null : Uri.parse(link);
  }
}
