import '../../categories/domain/entities/category.dart';
import 'note_entry.dart';

/// One transaction to review in the chat.
final class NoteCard {
  const NoteCard({required this.entry, this.category, this.guessed = false, this.byGemini = false});

  final NoteEntry entry;

  /// Null only when the month has no category at all.
  final Category? category;

  /// [category] was found for the title; false is the "Unknown" catch-all.
  final bool guessed;

  /// Gemini read it, or picked its category; the card says so.
  final bool byGemini;
}
