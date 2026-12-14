import '../../../categories/domain/enums/category_enums.dart';
import '../../../categories/domain/savings_kinds.dart';
import 'transaction_record.dart';

/// Totals for one month, split by category role (PLAN.md §3).
final class MonthSummary {
  const MonthSummary({required this.income, required this.spent, required this.savings, required this.cardPayments, this.invested = 0});

  /// Sums [records]; savings and card payments stay out of [spent].
  factory MonthSummary.of(List<TransactionRecord> records) {
    int income = 0;
    int spent = 0;
    int savings = 0;
    int invested = 0;
    int cardPayments = 0;

    for (final TransactionRecord record in records) {
      if (record.isIncome) {
        income += record.amount;
      } else if (record.categoryRole == CategoryRole.savings) {
        savings += record.amount;
        if (SavingsKinds.isInvest(record.categoryId, record.categoryIcon)) invested += record.amount;
      } else if (record.categoryRole == CategoryRole.cardPayment) {
        cardPayments += record.amount;
      } else {
        spent += record.amount;
      }
    }

    return MonthSummary(income: income, spent: spent, savings: savings, cardPayments: cardPayments, invested: invested);
  }

  final int income;
  final int spent;
  /// Everything kept out of spending to put aside: Savings, Investing and any other savings-role category.
  final int savings;

  /// The Investing part of [savings].
  final int invested;
  final int cardPayments;

  /// [savings] without the Investing part.
  int get saved => savings - invested;

  /// Every outgoing dong lowers what is left, saved or spent.
  int get remaining => income - spent - savings - cardPayments;

  /// Share of income already gone, 0–1, for the progress bar.
  double get usedRatio => income <= 0 ? 0 : ((spent + savings + cardPayments) / income).clamp(0, 1).toDouble();
}
