import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/wallets/domain/wallet_group.dart';

Wallet _wallet(String id, {WalletKind kind = WalletKind.standard}) => Wallet(id: id, name: id, sortOrder: 0, kind: kind);

void main() {
  test('cash, then the accounts and added sources, then the credit lines, each in its given order', () {
    final List<Wallet> wallets = <Wallet>[
      _wallet('vcb_credit', kind: WalletKind.credit),
      _wallet('mine'),
      _wallet('cash'),
      _wallet('vcb'),
      _wallet('my_card', kind: WalletKind.credit),
    ];

    expect(WalletGroup.split(wallets).map((List<Wallet> part) => part.map((Wallet w) => w.id).toList()), <List<String>>[
      <String>['cash'],
      <String>['mine', 'vcb'],
      <String>['vcb_credit', 'my_card'],
    ]);
  });

  test('a part with no source is left out', () {
    expect(WalletGroup.split(<Wallet>[_wallet('vcb')]), hasLength(1));
  });
}
