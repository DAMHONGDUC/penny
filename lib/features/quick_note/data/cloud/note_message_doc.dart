/// Field names of one quick note message in `users/{uid}/quick_note_messages` (PLAN.md §2.11).
abstract final class NoteMessageDoc {
  static const String message = 'message';
  static const String sentAt = 'sentAt';
  static const String cards = 'cards';
}
