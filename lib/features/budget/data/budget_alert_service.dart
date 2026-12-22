import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/utils/money_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/domain/repositories/transaction_repository.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';

/// Runs after a save on this device: today's total against the limit, each threshold once a day.
/// A save that passes several at once raises only the highest; the lower ones count as sent.
final class BudgetAlertService {
  const BudgetAlertService(this._budget, this._transactions, this._gateway);

  final BudgetRepository _budget;
  final TransactionRepository _transactions;
  final NotificationGateway _gateway;

  /// Categories out of the budget: the user's picks plus those marked "not in the daily budget".
  static Set<String> outOfBudget(BudgetSettings settings, List<Category> categories) => <String>{
        ...settings.excludedCategoryIds,
        for (final Category category in categories)
          if (!category.inDailyBudget) category.id,
      };

  Future<List<int>> afterSave(TransactionRecord saved, {required List<Category> categories, required AppLocalizations l10n, DateTime? now}) async {
    final DateTime today = now ?? DateTime.now();

    try {
      final BudgetSettings settings = await _budget.read();

      if (!settings.isOn) return const <int>[];
      final DateTime start = DateTime(today.year, today.month, today.day);
      final List<TransactionRecord> records = await _transactions.listBetween(start, start.add(const Duration(days: 1)));
      final String dayKey = BudgetMath.dayKey(today);
      final Set<String> out = outOfBudget(settings, categories);
      final List<int> crossed = BudgetMath.alertsFor(
        settings: settings,
        saved: saved,
        today: records,
        outOfBudget: out,
        alreadySent: await _budget.sentOn(dayKey),
        now: today,
      );
      final int spent = BudgetMath.spentOn(today, records, outOfBudget: out);

      if (crossed.lastOrNull case final int percent) {
        await _gateway.show(
          Notice(
            id: switch (percent) {
              BudgetMath.overPercent => NoticeIds.budgetOver,
              BudgetMath.warnPercent => NoticeIds.budgetWarn,
              _ => NoticeIds.budgetHalf,
            },
            title: l10n.appName,
            body: text(l10n, settings, percent, spent),
            // The OS text may hide the amounts for a locked screen; the Notifications screen always names them.
            inboxBody: text(l10n, settings, percent, spent, showAmounts: true),
            payload: NoticePayload.budget,
          ),
        );
      }
      for (final int percent in crossed) {
        await _budget.markSent(dayKey, percent);
      }
      AppLogger.info(LogFlow.budget, 'alert/check', 'spending checked against the daily budget', <String, Object?>{'spent': spent, 'limit': settings.dailyAmount, 'alerts': crossed});

      return crossed;
    } catch (error, stackTrace) {
      // The transaction is saved already; a missed alert must not undo that.
      AppLogger.error(LogFlow.budget, 'alert/check', 'could not check spending against the budget', error, stackTrace, <String, Object?>{'transaction': saved.id});

      return const <int>[];
    }
  }

  static String text(AppLocalizations l10n, BudgetSettings settings, int percent, int spent, {bool showAmounts = false}) {
    final int limit = settings.dailyAmount ?? 0;
    final String spentText = '${MoneyUtils.format(spent)}${l10n.currencySuffix}';

    if (settings.hideAmounts && !showAmounts) return percent == BudgetMath.overPercent ? l10n.budgetNoticeOverHidden : l10n.budgetNoticeUsedHidden(percent);

    if (percent != BudgetMath.overPercent) return l10n.budgetNoticeUsed(spentText, '${MoneyUtils.format(limit)}${l10n.currencySuffix}');

    // The 100% alert fires on reaching the limit; "over" only when spending went past it.
    return spent > limit ? l10n.budgetNoticeOver(spentText, '${MoneyUtils.format(spent - limit)}${l10n.currencySuffix}') : l10n.budgetNoticeReached(spentText);
  }
}
