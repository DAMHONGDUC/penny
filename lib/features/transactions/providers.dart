import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/firebase/user_store.dart';
import '../../core/logging/app_logger.dart';
import '../../core/utils/month_utils.dart';
import '../bills/data/bill_album.dart';
import '../bills/data/bill_photo_store.dart';
import '../bills/data/bill_upload_queue.dart';
import '../bills/providers.dart';
import '../budget/providers.dart';
import '../fixed_bills/providers.dart';
import '../storage_mode/providers.dart';
import 'data/repositories/cloud_transaction_repository.dart';
import 'data/repositories/local_transaction_repository.dart';
import 'data/transaction_actions.dart';
import 'domain/entities/month_summary.dart';
import 'domain/entities/transaction_record.dart';
import 'domain/repositories/transaction_repository.dart';
import 'domain/transaction_list_filter.dart';

final Provider<TransactionRepository> transactionRepositoryProvider =
    Provider<TransactionRepository>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? LocalTransactionRepository(ref.watch(databaseProvider)) : CloudTransactionRepository(store);
});

final NotifierProvider<SelectedMonthController, String> selectedMonthProvider =
    NotifierProvider<SelectedMonthController, String>(SelectedMonthController.new);

/// The month Home and Statistics show; starts at the current month.
class SelectedMonthController extends Notifier<String> {
  @override
  String build() => MonthUtils.currentKey();

  void previous() => state = MonthUtils.previous(state);

  void next() => state = MonthUtils.next(state);

  void select(String monthKey) => state = monthKey;
}

final NotifierProvider<TransactionListFilterController, TransactionListFilter> transactionListFilterProvider =
    NotifierProvider<TransactionListFilterController, TransactionListFilter>(TransactionListFilterController.new);

/// The Transactions tab's filter; another month drops the day range, which belonged to the old one.
class TransactionListFilterController extends Notifier<TransactionListFilter> {
  @override
  TransactionListFilter build() {
    ref.listen<String>(selectedMonthProvider, (String? _, String _) => state = state.withoutDays());

    return const TransactionListFilter();
  }

  void set(TransactionListFilter filter) {
    AppLogger.info(LogFlow.transactions, 'filter set', <String, Object?>{'groups': filter.activeGroups.map((TxFilterGroup g) => g.name).toList()});
    state = filter;
  }

  void remove(TxFilterGroup group) => set(state.without(group));

  void clear() => set(const TransactionListFilter());
}

final StreamProviderFamily<List<TransactionRecord>, String> monthTransactionsProvider =
    StreamProvider.family<List<TransactionRecord>, String>((Ref ref, String monthKey) => ref.watch(transactionRepositoryProvider).watchMonth(monthKey));

final StreamProviderFamily<List<TransactionRecord>, (DateTime, DateTime)> rangeTransactionsProvider =
    StreamProvider.family<List<TransactionRecord>, (DateTime, DateTime)>(
      (Ref ref, (DateTime, DateTime) range) => ref.watch(transactionRepositoryProvider).watchBetween(range.$1, range.$2),
    );

/// What the Transactions tab lists before its filter: the picked day range, which may cross months, else the month.
final Provider<AsyncValue<List<TransactionRecord>>> listedTransactionsProvider = Provider<AsyncValue<List<TransactionRecord>>>((Ref ref) {
  final TransactionListFilter filter = ref.watch(transactionListFilterProvider);
  final DateTime? from = filter.from;

  if (from == null) return ref.watch(monthTransactionsProvider(ref.watch(selectedMonthProvider)));
  final DateTime to = filter.to ?? from;

  return ref.watch(rangeTransactionsProvider((from, DateTime(to.year, to.month, to.day + 1))));
});

final ProviderFamily<AsyncValue<MonthSummary>, String> monthSummaryProvider = Provider.family<AsyncValue<MonthSummary>, String>(
  (Ref ref, String monthKey) => ref.watch(monthTransactionsProvider(monthKey)).whenData(MonthSummary.of),
);

final StreamProvider<List<Wallet>> walletsProvider = StreamProvider<List<Wallet>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchWallets());

final StreamProvider<List<TransactionRecord>> pendingTransactionsProvider =
    StreamProvider<List<TransactionRecord>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchPending());

final StreamProvider<List<TransactionRecord>> billTransactionsProvider =
    StreamProvider<List<TransactionRecord>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchWithBills());

final Provider<BillPhotoStore> billPhotoStoreProvider = Provider<BillPhotoStore>((Ref ref) => BillPhotoStore(cloud: ref.watch(billCloudProvider), queue: BillUploadQueue(ref.watch(preferencesProvider))));

final Provider<TransactionActions> transactionActionsProvider = Provider<TransactionActions>(
  (Ref ref) => TransactionActions(
    ref.watch(transactionRepositoryProvider),
    ref.watch(budgetAlertServiceProvider),
    ref.watch(savedQrRepositoryProvider),
    ref.watch(billReminderServiceProvider),
    ref.watch(billPhotoStoreProvider),
    BillAlbum(ref.watch(preferencesProvider)),
  ),
);

/// Every transaction, newest first, for search; read again each time the search opens.
final FutureProvider<List<TransactionRecord>> allTransactionsProvider = FutureProvider<List<TransactionRecord>>((Ref ref) async {
  final List<TransactionRecord> records = await ref.watch(transactionRepositoryProvider).listBetween(DateTime(2000), DateTime.now().add(const Duration(days: 1)));

  return records..sort((TransactionRecord a, TransactionRecord b) => b.occurredAt.compareTo(a.occurredAt));
});

/// One transaction for the detail screen; invalidated after each change there.
final FutureProviderFamily<TransactionRecord?, String> transactionProvider =
    FutureProvider.family<TransactionRecord?, String>((Ref ref, String id) => ref.watch(transactionRepositoryProvider).get(id));
