import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import 'note_card.dart';

/// A card on screen: what was read, as corrected in the edit sheet, and the transaction once saved.
class NoteDraft {
  NoteDraft(this.card, this.amount) : title = card.entry.title, category = card.category;

  final NoteCard card;
  int amount;
  String title;
  Category? category;

  /// The source picked for this one; null follows the default.
  String? walletId;

  /// The user chose [category] in the sheet.
  bool categoryPicked = false;

  CategoryKind get kind => category?.kind ?? card.entry.kind;
  bool saving = false;
  TransactionRecord? saved;
}
