import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/firebase/user_store.dart';
import '../storage_mode/providers.dart';
import 'data/cloud_receipt_repository.dart';
import 'data/local_receipt_repository.dart';
import 'domain/receipt_repository.dart';

/// True while shared receipts are being matched, so the "Paid X?" sheet waits and never asks about one a receipt just closed.
final NotifierProvider<ReceiptInboxBusy, bool> receiptInboxBusyProvider = NotifierProvider<ReceiptInboxBusy, bool>(ReceiptInboxBusy.new);

final class ReceiptInboxBusy extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool busy) => state = busy;
}

final Provider<ReceiptRepository> receiptRepositoryProvider = Provider<ReceiptRepository>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? LocalReceiptRepository(ref.watch(databaseProvider)) : CloudReceiptRepository(store);
});
