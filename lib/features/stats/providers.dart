import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';
import 'domain/spending_breakdown.dart';

final ProviderFamily<AsyncValue<SpendingBreakdown>, String> spendingBreakdownProvider = Provider.family<AsyncValue<SpendingBreakdown>, String>(
  (Ref ref, String monthKey) => ref.watch(monthTransactionsProvider(monthKey)).whenData((List<TransactionRecord> records) => SpendingBreakdown.of(records)),
);
