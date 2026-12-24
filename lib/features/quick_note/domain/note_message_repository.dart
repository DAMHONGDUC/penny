import 'note_message.dart';

/// The chat as it is kept (PLAN.md §2.11). Failures are [NoteStoreException]s.
abstract interface class NoteMessageRepository {
  /// Keeps a sentence that has been read.
  Future<void> add(NoteMessage message);

  /// Writes the cards as they are now; a message already cleared stays cleared.
  Future<void> update(NoteMessage message);

  /// The newest [limit] messages older than [before], oldest first.
  Future<List<NoteMessage>> page({NoteMessage? before, int limit});

  /// Removes every message, never a transaction.
  Future<void> clear();
}

/// A store failure without its cause, whose text could quote what the user wrote.
final class NoteStoreException implements Exception {
  const NoteStoreException(this.cause);

  final Type cause;

  @override
  String toString() => 'NoteStoreException($cause)';
}
