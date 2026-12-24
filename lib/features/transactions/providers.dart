import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/logging/app_logger.dart';
import '../../core/permissions/permission_gateway.dart';
import '../../core/permissions/providers.dart';
import '../../core/utils/month_utils.dart';
import '../ai/providers.dart';
import '../bills/data/bill_album.dart';
import '../bills/data/bill_photo_store.dart';
import '../bills/data/bill_upload_queue.dart';
import '../budget/providers.dart';
import '../fixed_bills/providers.dart';
import '../notifications/providers.dart';
import 'data/category_advisor.dart';
import 'data/place_tagger.dart';
import 'data/repositories/local_transaction_repository.dart';
import 'data/transaction_actions.dart';
import 'domain/entities/month_summary.dart';
import 'domain/entities/transaction_record.dart';
import 'domain/repositories/transaction_repository.dart';
import 'domain/transaction_list_filter.dart';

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
    AppLogger.info(LogFlow.transactions, 'list/filter', 'transaction list filter changed', <String, Object?>{'groups': filter.activeGroups.map((TxFilterGroup g) => g.name).toList()});
    state = filter;
  }

  void remove(TxFilterGroup group) => set(state.without(group));

  void clear() => set(const TransactionListFilter());
}

final NotifierProvider<RevealTransactionController, String?> revealTransactionProvider =
    NotifierProvider<RevealTransactionController, String?>(RevealTransactionController.new);

/// The id of a just-saved transaction for the Transactions tab to scroll to the top and flash once; the tab consumes it.
class RevealTransactionController extends Notifier<String?> {
  @override
  String? build() => null;

  /// Shows [occurredAt]'s month with no filter, so the row is sure to be listed.
  void reveal(String id, DateTime occurredAt) {
    AppLogger.info(LogFlow.transactions, 'list/reveal', 'list scrolls to the new transaction and flashes it', <String, Object?>{'id': id, 'month': MonthUtils.keyOf(occurredAt)});
    ref.read(selectedMonthProvider.notifier).select(MonthUtils.keyOf(occurredAt));
    ref.read(transactionListFilterProvider.notifier).clear();
    state = id;
  }

  void consume() => state = null;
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

/// Suggests a category for a title; one instance, so Gemini's answers are remembered across screens.
final Provider<CategoryAdvisor> categoryAdvisorProvider = Provider<CategoryAdvisor>(
  (Ref ref) => CategoryAdvisor(ref.watch(transactionRepositoryProvider), () => ref.read(aiGatewayProvider)),
);

final StreamProvider<List<Wallet>> walletsProvider = StreamProvider<List<Wallet>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchWallets());

final StreamProvider<List<TransactionRecord>> pendingTransactionsProvider =
    StreamProvider<List<TransactionRecord>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchPending());

final StreamProvider<List<TransactionRecord>> billTransactionsProvider =
    StreamProvider<List<TransactionRecord>>((Ref ref) => ref.watch(transactionRepositoryProvider).watchWithBills());

final Provider<BillPhotoStore> billPhotoStoreProvider = Provider<BillPhotoStore>((Ref ref) => BillPhotoStore(queue: BillUploadQueue(ref.watch(preferencesProvider))));

final Provider<TransactionActions> transactionActionsProvider = Provider<TransactionActions>(
  (Ref ref) => TransactionActions(
    ref.watch(transactionRepositoryProvider),
    ref.watch(budgetAlertServiceProvider),
    ref.watch(savedQrRepositoryProvider),
    ref.watch(billReminderServiceProvider),
    ref.watch(billPhotoStoreProvider),
    BillAlbum(ref.watch(preferencesProvider)),
    inbox: ref.watch(inboxNotesProvider),
    places: ref.watch(placeTaggerProvider),
  ),
);

final Provider<PlaceTagger> placeTaggerProvider = Provider<PlaceTagger>(
  (Ref ref) => PlaceTagger(
    ref.watch(transactionRepositoryProvider),
    ref.watch(permissionGatewayProvider),
    onTagged: (String id) => ref.invalidate(transactionProvider(id)),
  ),
);

/// Asks for the location once per launch while the system still can, so the first transaction already gets its place.
/// "Allow once" goes back to never asked, and is then asked again at the next launch.
final FutureProvider<void> askLocationProvider = FutureProvider<void>((Ref ref) async {
  final PermissionGateway gateway = ref.watch(permissionGatewayProvider);

  if (await gateway.status(AppPermission.location) == PermissionState.undetermined) await gateway.request(AppPermission.location);
});

/// Every transaction, newest first, for search; read again each time the search opens.
final FutureProvider<List<TransactionRecord>> allTransactionsProvider = FutureProvider<List<TransactionRecord>>((Ref ref) async {
  final List<TransactionRecord> records = await ref.watch(transactionRepositoryProvider).listBetween(DateTime(2000), DateTime.now().add(const Duration(days: 1)));

  return records..sort((TransactionRecord a, TransactionRecord b) => b.occurredAt.compareTo(a.occurredAt));
});

/// One transaction for the detail screen; invalidated after each change there.
final FutureProviderFamily<TransactionRecord?, String> transactionProvider =
    FutureProvider.family<TransactionRecord?, String>((Ref ref, String id) => ref.watch(transactionRepositoryProvider).get(id));
