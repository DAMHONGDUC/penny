import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../domain/note_draft.dart';
import '../../domain/note_message.dart';
import '../../domain/note_message_repository.dart';
import '../note_cards_codec.dart';

/// The chat in the local database, each message logged by id only.
final class LocalNoteMessageRepository implements NoteMessageRepository {
  const LocalNoteMessageRepository(this._db, this._categories, this._transactions);

  static const int pageSize = 20;

  final AppDatabase _db;
  final Future<List<Category>> Function(String month, CategoryKind kind) _categories;
  final TransactionRepository _transactions;

  @override
  Future<void> add(NoteMessage message) => _guarded('history/add', <String, Object?>{'id': message.id, 'cards': message.cards?.length}, () {
    return _db.into(_db.quickNoteMessages).insert(
          QuickNoteMessagesCompanion.insert(
            id: message.id,
            message: message.text,
            sentAt: message.sentAt,
            cards: NoteCardsCodec.encode(message.cards ?? const <NoteDraft>[]),
          ),
        );
  });

  @override
  Future<void> update(NoteMessage message) => _guarded('history/update', <String, Object?>{'id': message.id}, () {
    final QuickNoteMessagesCompanion change = QuickNoteMessagesCompanion(cards: Value<String>(NoteCardsCodec.encode(message.cards ?? const <NoteDraft>[])));

    return (_db.update(_db.quickNoteMessages)..where(($QuickNoteMessagesTable t) => t.id.equals(message.id))).write(change);
  });

  @override
  Future<List<NoteMessage>> page({NoteMessage? before, int limit = pageSize}) => _guarded('history/page', <String, Object?>{'before': before?.id}, () async {
    final SimpleSelectStatement<$QuickNoteMessagesTable, QuickNoteMessageRow> query = _db.select(_db.quickNoteMessages)
      ..orderBy(<OrderingTerm Function($QuickNoteMessagesTable)>[
        ($QuickNoteMessagesTable t) => OrderingTerm.desc(t.sentAt),
        ($QuickNoteMessagesTable t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);

    if (before != null) {
      query.where(($QuickNoteMessagesTable t) => t.sentAt.isSmallerThanValue(before.sentAt) | (t.sentAt.equals(before.sentAt) & t.id.isSmallerThanValue(before.id)));
    }
    final Map<(String, CategoryKind), List<Category>> months = <(String, CategoryKind), List<Category>>{};
    final List<NoteMessage> messages = <NoteMessage>[];

    for (final QuickNoteMessageRow row in (await query.get()).reversed) {
      final List<NoteDraft> cards = await NoteCardsCodec.decode(
        row.cards,
        category: (String id, DateTime at, CategoryKind kind) async {
          final (String, CategoryKind) key = (MonthUtils.keyOf(at), kind);
          final List<Category> categories = months[key] ??= await _categories(key.$1, kind);

          return categories.where((Category c) => c.id == id).firstOrNull;
        },
        transaction: (String id) => _transactions.get(id),
      );

      messages.add(NoteMessage(id: row.id, text: row.message, sentAt: row.sentAt, cards: cards));
    }

    return messages;
  });

  @override
  Future<void> clear() => _guarded('history/clear', const <String, Object?>{}, () => _db.delete(_db.quickNoteMessages).go());

  /// Logs and rethrows the type only: a database or JSON error quotes the message it failed on.
  Future<T> _guarded<T>(String step, Map<String, Object?> data, Future<T> Function() run) async {
    try {
      final T result = await run();

      AppLogger.info(LogFlow.quickNote, step, 'chat history done', data);

      return result;
    } catch (error, stackTrace) {
      final NoteStoreException safe = NoteStoreException(error.runtimeType);

      AppLogger.error(LogFlow.quickNote, step, 'chat history failed', safe, stackTrace, data);
      Error.throwWithStackTrace(safe, stackTrace);
    }
  }
}
