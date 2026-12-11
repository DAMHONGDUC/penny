import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/local_receipt_repository.dart';

final Provider<LocalReceiptRepository> receiptRepositoryProvider = Provider<LocalReceiptRepository>((Ref ref) => LocalReceiptRepository(ref.watch(databaseProvider)));
