import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/firebase/user_store.dart';
import '../storage_mode/providers.dart';
import 'data/cloud_merchant_repository.dart';
import 'data/local_merchant_repository.dart';
import 'domain/merchant_repository.dart';

final Provider<MerchantRepository> merchantRepositoryProvider = Provider<MerchantRepository>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? LocalMerchantRepository(ref.watch(databaseProvider)) : CloudMerchantRepository(store);
});

/// The pending payment whose bank app was just opened; asked about once Penny is back.
final NotifierProvider<PendingPromptController, String?> pendingPromptProvider = NotifierProvider<PendingPromptController, String?>(PendingPromptController.new);

final class PendingPromptController extends Notifier<String?> {
  @override
  String? build() => null;

  void ask(String transactionId) => state = transactionId;

  void clear() => state = null;
}
