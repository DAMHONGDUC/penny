import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/local_wallet_repository.dart';
import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';
import 'domain/credit_card.dart';
import 'domain/wallet_repository.dart';

final Provider<WalletRepository> walletRepositoryProvider = Provider<WalletRepository>((Ref ref) => LocalWalletRepository(ref.watch(databaseProvider)));

/// Every credit card with its debt now.
final StreamProvider<List<CreditCard>> creditCardsProvider = StreamProvider<List<CreditCard>>((Ref ref) => ref.watch(walletRepositoryProvider).watchCards());

/// "Trả nợ thẻ" payments onto one card, newest first.
final StreamProviderFamily<List<TransactionRecord>, String> cardPaymentsProvider =
    StreamProvider.family<List<TransactionRecord>, String>((Ref ref, String cardId) => ref.watch(transactionRepositoryProvider).watchCardPayments(cardId));
