import 'budget.dart';

/// The daily budget and the alerts already sent. Cloud and local implementations share this contract.
abstract interface class BudgetRepository {
  Stream<BudgetSettings> watch();

  Future<BudgetSettings> read();

  Future<void> save(BudgetSettings settings);

  /// Thresholds (80, 100) already alerted on [dayKey].
  Future<Set<int>> sentOn(String dayKey);

  Future<void> markSent(String dayKey, int threshold);
}
