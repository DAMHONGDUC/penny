import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/wallets/data/local_wallet_repository.dart';
import 'package:penny/features/wallets/domain/credit_card.dart';
import 'package:penny/features/wallets/domain/wallet_repository.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late LocalWalletRepository wallets;
  late LocalTransactionRepository transactions;

  setUp(() {
    db = TestDatabase.open();
    wallets = LocalWalletRepository(db);
    transactions = LocalTransactionRepository(db);
  });

  tearDown(() => db.close());

  Future<String> spend(
    String walletId,
    int amount, {
    CategoryKind kind = CategoryKind.expense,
    TransactionStatus status = TransactionStatus.paid,
    CategoryRole role = CategoryRole.spending,
    DateTime? at,
  }) =>
      transactions.add(
        TransactionDraft(
          kind: kind,
          amount: amount,
          categoryId: 'food',
          categoryName: 'Ăn uống',
          categoryIcon: 'food',
          categoryRole: role,
          walletId: walletId,
          note: '',
          occurredAt: at ?? DateTime.now().add(const Duration(seconds: 1)),
          status: status,
        ),
      );

  Future<int> owedOn(String id) async => (await wallets.watchCards().first).singleWhere((CreditCard c) => c.wallet.id == id).owed;

  test('a new source comes after the seeded ones and shows with its kind', () async {
    final String id = await wallets.add(name: 'Ví Zalo', kind: WalletKind.standard);
    final List<Wallet> all = await transactions.watchWallets().first;

    expect(all.last.id, id);
    expect(all.last.kind, WalletKind.standard);
    expect((await wallets.watchCards().first).map((CreditCard c) => c.wallet.id), isNot(contains(id)));
  });

  test('a card owes its opening debt, plus paid spending on it, less refunds', () async {
    final String card = await wallets.add(name: 'Visa', kind: WalletKind.credit, owed: 1000000);

    await spend(card, 300000);
    await spend(card, 50000, kind: CategoryKind.income);
    // A QR payment still waiting for "did you pay?" is not on the card yet.
    await spend(card, 999000, status: TransactionStatus.pending);

    expect(await owedOn(card), 1250000);
  });

  test('updating the balance starts the debt again from the figure set', () async {
    final String card = await wallets.add(name: 'Visa', kind: WalletKind.credit, owed: 0);
    final DateTime now = DateTime.now();

    // The card was set up two hours ago and used an hour ago.
    await (db.update(db.wallets)..where(($WalletsTable w) => w.id.equals(card))).write(WalletsCompanion(creditOwedAt: Value<DateTime?>(now.subtract(const Duration(hours: 2)))));
    await spend(card, 300000, at: now.subtract(const Duration(hours: 1)));
    expect(await owedOn(card), 300000);

    await wallets.setOwed(card, 2000000);
    expect(await owedOn(card), 2000000);
  });


  test('a seeded source or one in use is kept; an unused one the user added goes', () async {
    final String used = await wallets.add(name: 'Visa', kind: WalletKind.credit);
    final String unused = await wallets.add(name: 'Ví Zalo', kind: WalletKind.standard);

    await spend(used, 10000);
    expect(await wallets.delete('vcb'), WalletDeleteBlock.seeded);
    expect(await wallets.delete('cash'), WalletDeleteBlock.seeded);
    expect(await wallets.delete(used), WalletDeleteBlock.inUse);
    expect(await wallets.delete(unused), isNull);
    expect((await transactions.watchWallets().first).map((Wallet w) => w.id), isNot(contains(unused)));
  });

  test('only the shipped sources are seeded, shown: four accounts, then two credit lines owing nothing', () async {
    final List<Wallet> all = await transactions.watchWallets().first;
    final List<CreditCard> cards = await wallets.watchCards().first;

    expect(all.map((Wallet w) => w.id), <String>['cash', 'vcb', 'vietinbank', 'momo', 'vietinbank_credit', 'momo_later']);
    expect(all.map((Wallet w) => w.hidden), everyElement(isFalse));
    expect(cards.map((CreditCard c) => (c.wallet.id, c.owed)), <(String, int)>[('vietinbank_credit', 0), ('momo_later', 0)]);
  });

  test('a source can be hidden, and shown again', () async {
    Future<bool> hiddenOf(String id) async => (await transactions.watchWallets().first).singleWhere((Wallet w) => w.id == id).hidden;

    await wallets.setHidden('vietinbank', hidden: true);
    expect(await hiddenOf('vietinbank'), isTrue);
    await wallets.setHidden('vietinbank', hidden: false);
    expect(await hiddenOf('vietinbank'), isFalse);
  });

  test('reorder puts the sources in the given order', () async {
    final List<String> ids = (await transactions.watchWallets().first).map((Wallet w) => w.id).toList().reversed.toList();

    await wallets.reorder(ids);

    expect((await transactions.watchWallets().first).map((Wallet w) => w.id), ids);
  });
}
