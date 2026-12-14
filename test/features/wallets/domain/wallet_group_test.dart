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

  test('Ví holds cash, the e-wallets and added sources; Ngân hàng the banks; Tín dụng the credit lines', () {
    expect(WalletTab.of(_wallet('cash')), WalletTab.wallet);
    expect(WalletTab.of(_wallet('momo')), WalletTab.wallet);
    expect(WalletTab.of(_wallet('viettelmoney')), WalletTab.wallet);
    expect(WalletTab.of(_wallet('mine')), WalletTab.wallet);
    expect(WalletTab.of(_wallet('vcb')), WalletTab.bank);
    expect(WalletTab.of(_wallet('mbbank')), WalletTab.bank);
    expect(WalletTab.of(_wallet('momo_later', kind: WalletKind.credit)), WalletTab.credit);
    expect(WalletTab.of(_wallet('acb_credit', kind: WalletKind.credit)), WalletTab.credit);
  });
}
