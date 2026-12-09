import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/utils/month_utils.dart';
import 'data/repositories/local_transaction_repository.dart';
import 'domain/entities/month_summary.dart';
import 'domain/entities/transaction_record.dart';
import 'domain/repositories/transaction_repository.dart';

final Provider<TransactionRepository> transactionRepositoryProvider =
    Provider<TransactionRepository>((Ref ref) => LocalTransactionRepository(ref.watch(databaseProvider)));

final NotifierProvider<SelectedMonthController, String> selectedMonthProvider =
    NotifierProvider<SelectedMonthController, String>(SelectedMonthController.new);

/// The month Home and Statistics show; starts at the current month.
class SelectedMonthController extends Notifier<String> {
  @override
  String build() => MonthUtils.currentKey();

  void previous() => state = MonthUtils.previous(state);

  void next() => state = MonthUtils.next(state);
}

final StreamProviderFamily<List<TransactionRecord>, String> monthTransactionsProvider =
    StreamProvider.family<List<TransactionRecord>, String>((Ref ref, String monthKey) => ref.watch(transactionRepositoryProvider).watchMonth(monthKey));

final ProviderFamily<AsyncValue<MonthSummary>, String> monthSummaryProvider = Provider.family<AsyncValue<MonthSummary>, String>(
  (Ref ref, String monthKey) => ref.watch(monthTransactionsProvider(monthKey)).whenData(MonthSummary.of),
);

final StreamProvider<List<Wallet>> walletsProvider = StreamProvider<List<Wallet>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchWallets());
