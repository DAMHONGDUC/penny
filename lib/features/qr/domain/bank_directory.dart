/// A bank Penny can name and open.
final class BankApp {
  const BankApp({required this.bin, required this.name, this.walletId, this.appLink, this.codeLink});

  final String bin;
  final String name;

  /// The seeded source for this bank, when Penny ships one; its credit line is `<walletId>_credit`.
  final String? walletId;

  /// The bank app's own URL scheme link, opened straight into the app.
  /// The same scheme on iOS and Android.
  final String? appLink;

  /// The app's own link that takes a whole payment code, as if it had been scanned there: the code goes at the end.
  /// Read from the app itself, not documented, so an update of that app can drop it.
  final String? codeLink;

  /// The bank's app icon from the App Store, or null when it has no app (the plain bank icon shows then).
  String? get logoAsset => BankDirectory.noApp.contains(bin) ? null : '${BankDirectory.logoFolder}$bin.png';
}

/// Banks by BIN, for bank transfer codes; an unknown BIN still pays, it just shows the number.
final class BankDirectory {
  /// Where the bank app icons live, named by BIN: each bank's own App Store icon (160 px).
  static const String logoFolder = 'assets/banks/';

  /// Banks with no app of their own on the App Store (Ubank closed its app). Penny offers no source for them.
  static const Set<String> noApp = <String>{'546035'};

  /// E-wallets rather than banks: they have no credit card of their own (MoMo's pay-later line is seeded by hand).
  static const Set<String> eWallets = <String>{'971025', '971005', '971011'};

  static const List<BankApp> all = <BankApp>[
    BankApp(bin: '970436', name: 'Vietcombank', walletId: 'vcb', appLink: 'vietcombankmobile://'),
    BankApp(bin: '970415', name: 'VietinBank', walletId: 'vietinbank', appLink: 'vietinbankipay://'),
    BankApp(bin: '971025', name: 'MoMo', walletId: 'momo', appLink: 'momo://', codeLink: 'momo://?action=shareExtension&code='),
    BankApp(bin: '970418', name: 'BIDV', walletId: 'bidv', appLink: 'bidv.smartbanking.partner://payment'),
    BankApp(bin: '970407', name: 'Techcombank', walletId: 'tcb', appLink: 'tcb://applink'),
    BankApp(bin: '970422', name: 'MB Bank', walletId: 'mbbank', appLink: 'mbbank://'),
    BankApp(bin: '970416', name: 'ACB', walletId: 'acb', appLink: 'acbone://'),
    // No app link yet: a QR payment from one of these opens no app, the source is still offered.
    BankApp(bin: '970405', name: 'Agribank', walletId: 'agribank'),
    BankApp(bin: '970432', name: 'VPBank', walletId: 'vpbank'),
    BankApp(bin: '970423', name: 'TPBank', walletId: 'tpbank'),
    BankApp(bin: '970403', name: 'Sacombank', walletId: 'sacombank'),
    BankApp(bin: '970437', name: 'HDBank', walletId: 'hdbank'),
    BankApp(bin: '970441', name: 'VIB', walletId: 'vib'),
    BankApp(bin: '970443', name: 'SHB', walletId: 'shb'),
    BankApp(bin: '970431', name: 'Eximbank', walletId: 'eximbank'),
    BankApp(bin: '970426', name: 'MSB', walletId: 'msb'),
    BankApp(bin: '970448', name: 'OCB', walletId: 'ocb'),
    BankApp(bin: '970440', name: 'SeABank', walletId: 'seabank'),
    BankApp(bin: '970449', name: 'LPBank', walletId: 'lpbank'),
    BankApp(bin: '970454', name: 'BVBank', walletId: 'bvbank'),
    BankApp(bin: '970429', name: 'SCB', walletId: 'scb'),
    BankApp(bin: '970409', name: 'Bac A Bank', walletId: 'bacabank'),
    BankApp(bin: '970412', name: 'PVcomBank', walletId: 'pvcombank'),
    BankApp(bin: '970419', name: 'NCB', walletId: 'ncb'),
    BankApp(bin: '970425', name: 'ABBANK', walletId: 'abbank'),
    BankApp(bin: '970427', name: 'VietABank', walletId: 'vietabank'),
    BankApp(bin: '970428', name: 'Nam A Bank', walletId: 'namabank'),
    BankApp(bin: '970430', name: 'PGBank', walletId: 'pgbank'),
    BankApp(bin: '970433', name: 'Vietbank', walletId: 'vietbank'),
    BankApp(bin: '970438', name: 'BaoViet Bank', walletId: 'baovietbank'),
    BankApp(bin: '970452', name: 'KienlongBank', walletId: 'kienlongbank'),
    BankApp(bin: '970400', name: 'Saigonbank', walletId: 'saigonbank'),
    BankApp(bin: '970406', name: 'DongA Bank', walletId: 'donga'),
    BankApp(bin: '970408', name: 'GPBank', walletId: 'gpbank'),
    BankApp(bin: '970424', name: 'Shinhan Bank', walletId: 'shinhan'),
    BankApp(bin: '970457', name: 'Woori Bank', walletId: 'woori'),
    BankApp(bin: '970458', name: 'UOB', walletId: 'uob'),
    BankApp(bin: '970410', name: 'Standard Chartered', walletId: 'standardchartered'),
    BankApp(bin: '458761', name: 'HSBC', walletId: 'hsbc'),
    BankApp(bin: '546034', name: 'CAKE', walletId: 'cake'),
    BankApp(bin: '546035', name: 'Ubank'),
    BankApp(bin: '963388', name: 'Timo', walletId: 'timo'),
    BankApp(bin: '971005', name: 'Viettel Money', walletId: 'viettelmoney'),
    BankApp(bin: '971011', name: 'VNPT Money', walletId: 'vnptmoney'),
  ];

  /// Null for a code with no bank (not a bank transfer) or a BIN Penny does not know.
  static BankApp? byBin(String? bin) => bin == null ? null : all.where((BankApp bank) => bank.bin == bin).firstOrNull;

  /// The wallet whose bank app the user pays with, by wallet id.
  static BankApp? byWallet(String walletId) => all.where((BankApp bank) => bank.walletId == walletId).firstOrNull;

  /// The bank app's own link: opens the app itself, never a web page in between. [code] goes along when the app takes one.
  static Uri? deeplink(String walletId, {String code = ''}) {
    final BankApp? bank = byWallet(walletId);
    final String? codeLink = bank?.codeLink;
    final String? link = codeLink == null || code.isEmpty ? bank?.appLink : '$codeLink${Uri.encodeComponent(code)}';

    return link == null ? null : Uri.parse(link);
  }
}
