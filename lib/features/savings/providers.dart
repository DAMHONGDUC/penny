import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderFamily;

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import '../../core/notifications/providers.dart';
import '../../core/utils/month_utils.dart';
import '../transactions/domain/entities/transaction_record.dart';
import '../transactions/providers.dart';
import 'data/savings_reminder_service.dart';
import 'domain/savings_goal.dart';

final NotifierProvider<SavingsGoalController, SavingsGoal> savingsGoalProvider = NotifierProvider<SavingsGoalController, SavingsGoal>(SavingsGoalController.new);

final Provider<SavingsReminderService> savingsReminderServiceProvider = Provider<SavingsReminderService>((Ref ref) => SavingsReminderService(ref.watch(notificationGatewayProvider)));

/// This month's transactions into [SavingsPot], newest first as the month list gives them.
final ProviderFamily<List<TransactionRecord>, SavingsPot> potRecordsProvider = Provider.family<List<TransactionRecord>, SavingsPot>((Ref ref, SavingsPot pot) {
  final List<TransactionRecord> month = ref.watch(monthTransactionsProvider(MonthUtils.currentKey())).value ?? const <TransactionRecord>[];

  return month.where(pot.holds).toList();
});

/// What [SavingsPot] holds this month.
final ProviderFamily<int, SavingsPot> potTotalProvider = Provider.family<int, SavingsPot>(
  (Ref ref, SavingsPot pot) => ref.watch(potRecordsProvider(pot)).fold(0, (int sum, TransactionRecord r) => sum + r.amount),
);

/// Every target set is met this month.
final Provider<bool> savingsMetProvider = Provider<bool>(
  (Ref ref) => ref.watch(savingsGoalProvider).met(saved: ref.watch(potTotalProvider(SavingsPot.savings)), invested: ref.watch(potTotalProvider(SavingsPot.invest))),
);

/// The goal lives in preferences, like the other per-device settings.
class SavingsGoalController extends Notifier<SavingsGoal> {
  @override
  SavingsGoal build() {
    final prefs = ref.read(preferencesProvider);

    return SavingsGoal(
      target: prefs.getInt(PreferenceKeys.savingsTarget) ?? 0,
      investTarget: prefs.getInt(PreferenceKeys.investTarget) ?? 0,
      remindOn: prefs.getBool(PreferenceKeys.savingsRemindOn) ?? true,
      remindMinutes: prefs.getInt(PreferenceKeys.savingsRemindMinutes) ?? SavingsGoal.defaultRemindMinutes,
    );
  }

  Future<void> save(SavingsGoal goal) async {
    final prefs = ref.read(preferencesProvider);

    state = goal;
    try {
      await prefs.setInt(PreferenceKeys.savingsTarget, goal.target);
      await prefs.setInt(PreferenceKeys.investTarget, goal.investTarget);
      await prefs.setBool(PreferenceKeys.savingsRemindOn, goal.remindOn);
      await prefs.setInt(PreferenceKeys.savingsRemindMinutes, goal.remindMinutes);
      AppLogger.info(LogFlow.settings, 'savingsGoal/save', 'savings goal saved', <String, Object?>{'savings': goal.target > 0, 'invest': goal.investTarget > 0, 'remind': goal.remindOn, 'minutes': goal.remindMinutes});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'savingsGoal/save', 'could not save the savings goal', error, stackTrace);
    }
  }
}
