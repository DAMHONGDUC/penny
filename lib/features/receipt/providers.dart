import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/local_receipt_repository.dart';

/// True while shared receipts are being matched, so the "Paid X?" sheet waits and never asks about one a receipt just closed.
final NotifierProvider<ReceiptInboxBusy, bool> receiptInboxBusyProvider = NotifierProvider<ReceiptInboxBusy, bool>(ReceiptInboxBusy.new);

final class ReceiptInboxBusy extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool busy) => state = busy;
}

final Provider<LocalReceiptRepository> receiptRepositoryProvider = Provider<LocalReceiptRepository>((Ref ref) => LocalReceiptRepository(ref.watch(databaseProvider)));
