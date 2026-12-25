import 'dart:convert';

import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../domain/note_card.dart';
import '../domain/note_draft.dart';
import '../domain/note_entry.dart';

/// The cards of one message as JSON. A category and a saved transaction are kept by id and looked up again.
abstract final class NoteCardsCodec {
  static String encode(List<NoteDraft> cards) => jsonEncode(<Map<String, Object?>>[for (final NoteDraft draft in cards) _encode(draft)]);

  static Future<List<NoteDraft>> decode(
    String json, {
    required Future<Category?> Function(String id, DateTime at, CategoryKind kind) category,
    required Future<TransactionRecord?> Function(String id) transaction,
  }) async {
    final List<NoteDraft> drafts = <NoteDraft>[];

    for (final Map<String, Object?> map in (jsonDecode(json) as List<Object?>).cast<Map<String, Object?>>()) {
      final DateTime at = DateTime.fromMillisecondsSinceEpoch(map[_at]! as int);
      final CategoryKind kind = CategoryKind.values.byName(map[_kind]! as String);
      final String? categoryId = map[_categoryId] as String?;
      final String? savedId = map[_savedId] as String?;
      final Category? found = categoryId == null ? null : await category(categoryId, at, CategoryKind.values.byName(map[_categoryKind]! as String));
      final NoteEntry entry = NoteEntry(title: map[_read]! as String, kind: kind, at: at, amount: map[_readAmount] as int?);
      final NoteCard card = NoteCard(entry: entry, category: found, guessed: map[_guessed]! as bool, byGemini: map[_byGemini]! as bool);
      final NoteDraft draft = NoteDraft(card, map[_amount]! as int)
        ..title = map[_title]! as String
        ..walletId = map[_walletId] as String?
        ..categoryPicked = map[_categoryPicked]! as bool;

      if (savedId != null) draft.saved = await transaction(savedId);
      drafts.add(draft);
    }

    return drafts;
  }

  static Map<String, Object?> _encode(NoteDraft draft) => <String, Object?>{
    _read: draft.card.entry.title,
    _kind: draft.card.entry.kind.name,
    _at: draft.card.entry.at.millisecondsSinceEpoch,
    _readAmount: draft.card.entry.amount,
    _amount: draft.amount,
    _title: draft.title,
    _categoryId: draft.category?.id,
    _categoryKind: draft.category?.kind.name,
    _walletId: draft.walletId,
    _categoryPicked: draft.categoryPicked,
    _guessed: draft.card.guessed,
    _byGemini: draft.card.byGemini,
    _savedId: draft.saved?.id,
  };

  static const String _read = 'read';
  static const String _kind = 'kind';
  static const String _at = 'at';
  static const String _readAmount = 'readAmount';
  static const String _amount = 'amount';
  static const String _title = 'title';
  static const String _categoryId = 'categoryId';
  static const String _categoryKind = 'categoryKind';
  static const String _walletId = 'walletId';
  static const String _categoryPicked = 'categoryPicked';
  static const String _guessed = 'guessed';
  static const String _byGemini = 'byGemini';
  static const String _savedId = 'savedId';
}
