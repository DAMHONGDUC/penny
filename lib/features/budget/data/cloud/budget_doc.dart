import '../../domain/budget.dart';

/// `settings/budget` ⇄ [BudgetSettings] (PLAN.md §2.4).
final class BudgetDoc {
  static const String dailyAmount = 'dailyAmount';
  static const String excludedCategoryIds = 'excludedCategoryIds';
  static const String notify = 'notify';
  static const String alertAt50 = 'alertAt50';
  static const String alertAt80 = 'alertAt80';
  static const String alertOver = 'alertOver';
  static const String hideAmounts = 'hideAmounts';

  /// On `budget_alerts/{yyyy-MM-dd}`: the thresholds already sent that day.
  static const String thresholds = 'thresholds';

  static Map<String, Object?> write(BudgetSettings settings) => <String, Object?>{
        dailyAmount: settings.dailyAmount,
        excludedCategoryIds: settings.excludedCategoryIds.toList()..sort(),
        notify: settings.notify,
        alertAt50: settings.alertAt50,
        alertAt80: settings.alertAt80,
        alertOver: settings.alertOver,
        hideAmounts: settings.hideAmounts,
      };

  /// A missing document reads as the defaults, as the local row does.
  static BudgetSettings read(Map<String, Object?>? data) => BudgetSettings(
        dailyAmount: (data?[dailyAmount] as num?)?.toInt(),
        excludedCategoryIds: ((data?[excludedCategoryIds] as List<Object?>?) ?? const <Object?>[]).whereType<String>().toSet(),
        notify: data?[notify] as bool? ?? true,
        alertAt50: data?[alertAt50] as bool? ?? true,
        alertAt80: data?[alertAt80] as bool? ?? true,
        alertOver: data?[alertOver] as bool? ?? true,
        hideAmounts: data?[hideAmounts] as bool? ?? true,
      );

  static Set<int> readThresholds(Map<String, Object?>? data) =>
      ((data?[thresholds] as List<Object?>?) ?? const <Object?>[]).whereType<num>().map((num value) => value.toInt()).toSet();
}
