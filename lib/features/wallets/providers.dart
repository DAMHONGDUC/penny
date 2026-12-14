import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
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

/// The source the user made the default, picked first whenever a transaction is recorded; null: the first shown source.
final NotifierProvider<DefaultWalletController, String?> defaultWalletProvider = NotifierProvider<DefaultWalletController, String?>(DefaultWalletController.new);

final class DefaultWalletController extends Notifier<String?> {
  @override
  String? build() => ref.read(preferencesProvider).getString(PreferenceKeys.defaultWallet);

  /// Makes [id] the default; null goes back to the first shown source.
  Future<void> set(String? id) async {
    try {
      final bool saved = id == null
          ? await ref.read(preferencesProvider).remove(PreferenceKeys.defaultWallet)
          : await ref.read(preferencesProvider).setString(PreferenceKeys.defaultWallet, id);

      state = id;
      AppLogger.info(LogFlow.wallets, 'default wallet', <String, Object?>{'id': id, 'saved': saved});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'default wallet not saved', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }
}
