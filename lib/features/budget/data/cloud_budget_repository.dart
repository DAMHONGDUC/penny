import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';
import 'cloud/budget_doc.dart';

/// The daily budget in Firestore (cloud mode); alerts sent are kept per day in `budget_alerts`.
final class CloudBudgetRepository implements BudgetRepository {
  const CloudBudgetRepository(this._store);

  final UserStore _store;

  @override
  Stream<BudgetSettings> watch() => _store.budget.snapshots().map((DocumentSnapshot<Map<String, Object?>> doc) => BudgetDoc.read(doc.data()));

  @override
  Future<BudgetSettings> read() async {
    try {
      return BudgetDoc.read((await _store.budget.get()).data());
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.budget, 'read failed', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> save(BudgetSettings settings) async => CloudWrite.send(LogFlow.budget, 'save', () => _store.budget.set(BudgetDoc.write(settings)), <String, Object?>{
        'daily': settings.dailyAmount,
        'excluded': settings.excludedCategoryIds.length,
        'notify': settings.notify,
        'at80': settings.alertAt80,
        'over': settings.alertOver,
        'hide': settings.hideAmounts,
      });

  @override
  Future<Set<int>> sentOn(String dayKey) async {
    try {
      return BudgetDoc.readThresholds((await _store.budgetAlerts.doc(dayKey).get()).data());
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.budget, 'sent on failed', error, stackTrace, <String, Object?>{'day': dayKey});
      rethrow;
    }
  }

  @override
  Future<void> markSent(String dayKey, int threshold) async => CloudWrite.send(
        LogFlow.budget,
        'alert sent',
        () => _store.budgetAlerts.doc(dayKey).set(<String, Object?>{
          BudgetDoc.thresholds: FieldValue.arrayUnion(<int>[threshold]),
        }, SetOptions(merge: true)),
        <String, Object?>{'day': dayKey, 'threshold': threshold},
      );
}
