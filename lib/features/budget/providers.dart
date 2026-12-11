import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/firebase/user_store.dart';
import '../../core/notifications/providers.dart';
import '../../core/utils/month_utils.dart';
import '../categories/domain/entities/category.dart';
import '../categories/domain/enums/category_enums.dart';
import '../categories/providers.dart';
import '../storage_mode/providers.dart';
import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';
import 'data/budget_alert_service.dart';
import 'data/cloud_budget_repository.dart';
import 'data/local_budget_repository.dart';
import 'domain/budget.dart';
import 'domain/budget_repository.dart';

final Provider<BudgetRepository> budgetRepositoryProvider = Provider<BudgetRepository>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? LocalBudgetRepository(ref.watch(databaseProvider)) : CloudBudgetRepository(store);
});

final StreamProvider<BudgetSettings> budgetSettingsProvider = StreamProvider<BudgetSettings>((Ref ref) => ref.watch(budgetRepositoryProvider).watch());

final Provider<BudgetAlertService> budgetAlertServiceProvider = Provider<BudgetAlertService>(
  (Ref ref) => BudgetAlertService(ref.watch(budgetRepositoryProvider), ref.watch(transactionRepositoryProvider), ref.watch(notificationGatewayProvider)),
);

/// Today's spending against the limit, for the Home row.
final class TodayBudget {
  const TodayBudget({required this.spent, required this.limit});

  final int spent;
  final int limit;

  bool get isOver => spent > limit;

  /// 0–1 for the bar.
  double get fraction => limit <= 0 ? 0 : (spent / limit).clamp(0, 1).toDouble();
}

/// Null while the budget is off.
final Provider<TodayBudget?> todayBudgetProvider = Provider<TodayBudget?>((Ref ref) {
  final BudgetSettings? settings = ref.watch(budgetSettingsProvider).value;

  if (settings == null || !settings.isOn) return null;
  final String monthKey = MonthUtils.currentKey();
  final List<TransactionRecord> records = ref.watch(monthTransactionsProvider(monthKey)).value ?? const <TransactionRecord>[];
  final List<Category> categories = ref.watch(monthCategoriesProvider((monthKey, CategoryKind.expense))).value ?? const <Category>[];
  final Set<String> out = BudgetAlertService.outOfBudget(settings, categories);

  return TodayBudget(spent: BudgetMath.spentOn(DateTime.now(), records, outOfBudget: out), limit: settings.dailyAmount ?? 0);
});
