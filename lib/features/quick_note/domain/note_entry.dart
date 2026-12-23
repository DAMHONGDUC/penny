import '../../categories/domain/enums/category_enums.dart';

/// One transaction read out of a sentence, before it has a category.
final class NoteEntry {
  const NoteEntry({required this.title, required this.kind, required this.at, this.amount});

  final String title;
  final CategoryKind kind;

  /// The day said, at the hour said or else the hour of writing.
  final DateTime at;

  /// Whole dong; null when the sentence has none, never a guess.
  final int? amount;
}
