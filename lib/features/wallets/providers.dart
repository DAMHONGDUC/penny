import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import 'data/local_wallet_repository.dart';
import 'domain/credit_card.dart';
import 'domain/wallet_repository.dart';

final Provider<WalletRepository> walletRepositoryProvider = Provider<WalletRepository>((Ref ref) => LocalWalletRepository(ref.watch(databaseProvider)));

/// Every credit card with its debt now.
final StreamProvider<List<CreditCard>> creditCardsProvider = StreamProvider<List<CreditCard>>((Ref ref) => ref.watch(walletRepositoryProvider).watchCards());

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
      AppLogger.info(LogFlow.wallets, 'default/choose', 'default wallet chosen', <String, Object?>{'id': id, 'saved': saved});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.wallets, 'default/choose', 'could not save the default wallet', error, stackTrace, <String, Object?>{'id': id});
      rethrow;
    }
  }
}

final NotifierProvider<LastWalletController, String?> lastWalletProvider = NotifierProvider<LastWalletController, String?>(LastWalletController.new);

/// The source the user picked last in a wallet sheet; recording starts on it, ahead of the default.
final class LastWalletController extends Notifier<String?> {
  @override
  String? build() => ref.read(preferencesProvider).getString(PreferenceKeys.lastWallet);

  Future<void> remember(String id) async {
    if (id == state) return;
    state = id;
    try {
      final bool saved = await ref.read(preferencesProvider).setString(PreferenceKeys.lastWallet, id);
      AppLogger.info(LogFlow.wallets, 'last/remember', 'last used wallet remembered', <String, Object?>{'id': id, 'saved': saved});
    } catch (error, stackTrace) {
      // Kept for this run; the next launch starts on the default again.
      AppLogger.error(LogFlow.wallets, 'last/remember', 'could not save the last used wallet', error, stackTrace, <String, Object?>{'id': id});
    }
  }
}
