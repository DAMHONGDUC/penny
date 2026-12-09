import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/local_merchant_repository.dart';

final Provider<LocalMerchantRepository> merchantRepositoryProvider = Provider<LocalMerchantRepository>((Ref ref) => LocalMerchantRepository(ref.watch(databaseProvider)));

/// The pending payment whose bank app was just opened; asked about once Penny is back.
final NotifierProvider<PendingPromptController, String?> pendingPromptProvider = NotifierProvider<PendingPromptController, String?>(PendingPromptController.new);

final class PendingPromptController extends Notifier<String?> {
  @override
  String? build() => null;

  void ask(String transactionId) => state = transactionId;

  void clear() => state = null;
}
