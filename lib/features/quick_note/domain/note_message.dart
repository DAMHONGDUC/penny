import 'note_draft.dart';

/// One sentence of the chat and the cards it gave.
class NoteMessage {
  NoteMessage({required this.id, required this.text, required this.sentAt, this.cards});

  final String id;
  final String text;
  final DateTime sentAt;

  /// Null while the sentence is read, and empty when it was not clear.
  List<NoteDraft>? cards;
}
