/// One amount of money read out of a sentence, with what was said about it.
final class SpendingEntry {
  const SpendingEntry({required this.title, required this.isIncome, required this.at, this.amount});

  final String title;
  final bool isIncome;

  /// The day said, at the hour said or else the hour of writing.
  final DateTime at;

  /// Whole dong; null when the sentence has none, never a guess.
  final int? amount;
}
