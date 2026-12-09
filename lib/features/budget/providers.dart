import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/notifications/providers.dart';
import '../transactions/providers.dart';
import 'data/budget_alert_service.dart';
import 'data/local_budget_repository.dart';
import 'domain/budget.dart';

final Provider<LocalBudgetRepository> budgetRepositoryProvider = Provider<LocalBudgetRepository>((Ref ref) => LocalBudgetRepository(ref.watch(databaseProvider)));

final StreamProvider<BudgetSettings> budgetSettingsProvider = StreamProvider<BudgetSettings>((Ref ref) => ref.watch(budgetRepositoryProvider).watch());

final Provider<BudgetAlertService> budgetAlertServiceProvider = Provider<BudgetAlertService>(
  (Ref ref) => BudgetAlertService(ref.watch(budgetRepositoryProvider), ref.watch(transactionRepositoryProvider), ref.watch(notificationGatewayProvider)),
);
