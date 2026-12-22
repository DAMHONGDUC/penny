import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/wallets/domain/wallet_group.dart';

Wallet _wallet(String id, {WalletKind kind = WalletKind.standard, bool hidden = false}) => Wallet(id: id, name: id, sortOrder: 0, kind: kind, hidden: hidden);

void main() {
  test('cash, then the e-wallets and added sources, then the banks, then the credit lines, each in its given order', () {
    final List<Wallet> wallets = <Wallet>[
      _wallet('vcb_credit', kind: WalletKind.credit),
      _wallet('mine'),
      _wallet('cash'),
      _wallet('vcb'),
      _wallet('momo'),
      _wallet('my_card', kind: WalletKind.credit),
    ];

    expect(WalletGroup.split(wallets).map((List<Wallet> part) => part.map((Wallet w) => w.id).toList()), <List<String>>[
      <String>['cash'],
      <String>['mine', 'momo'],
      <String>['vcb'],
      <String>['vcb_credit', 'my_card'],
    ]);
  });

  test('a part with no source is left out', () {
    expect(WalletGroup.split(<Wallet>[_wallet('vcb')]), hasLength(1));
  });

  test('a picker offers the shown sources, and a hidden one only while it is in use', () {
    final List<Wallet> wallets = <Wallet>[_wallet('cash'), _wallet('mbbank', hidden: true), _wallet('acb', hidden: true)];

    expect(WalletGroup.offered(wallets).map((Wallet w) => w.id), <String>['cash']);
    expect(WalletGroup.offered(wallets, keep: <String?>['acb', null]).map((Wallet w) => w.id), <String>['cash', 'acb']);
  });

  test('Tài khoản holds cash, the e-wallets, added sources and the banks; Tín dụng the credit lines', () {
    expect(WalletTab.of(_wallet('cash')), WalletTab.account);
    expect(WalletTab.of(_wallet('momo')), WalletTab.account);
    expect(WalletTab.of(_wallet('mine')), WalletTab.account);
    expect(WalletTab.of(_wallet('vcb')), WalletTab.account);
    expect(WalletTab.of(_wallet('momo_later', kind: WalletKind.credit)), WalletTab.credit);
    expect(WalletTab.of(_wallet('acb_credit', kind: WalletKind.credit)), WalletTab.credit);
  });

  test('a picker starts on the last picked source, then the default, then the first offered', () {
    final List<Wallet> offered = <Wallet>[_wallet('cash'), _wallet('momo'), _wallet('vcb')];

    expect(WalletGroup.pickDefault(offered, 'vcb', orElse: 'momo'), 'vcb');
    // The last pick is gone or hidden: the default takes over, then the first.
    expect(WalletGroup.pickDefault(offered, 'gone', orElse: 'momo'), 'momo');
    expect(WalletGroup.pickDefault(offered, null, orElse: 'gone'), 'cash');
    expect(WalletGroup.pickDefault(const <Wallet>[], 'vcb'), '');
  });
}
