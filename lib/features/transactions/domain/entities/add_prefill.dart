import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';

/// How firmly [AddPrefill.category] stands on the add screen.
/// - [hint]: the user's own history may beat it
/// - [shown]: it was on screen, so it stands while the title stays as given
/// - [picked]: the user chose it, so nothing replaces it
enum PrefillCategory { hint, shown, picked }

/// What the add screen opens with, read by the app from a sentence or a bill; an empty field was not found.
final class AddPrefill {
  const AddPrefill({this.amount, this.title = '', this.note = '', this.kind = CategoryKind.expense, this.category, this.categoryHold = PrefillCategory.hint, this.walletId, this.at, this.returns = false});

  final int? amount;
  final String title;
  final String note;
  final CategoryKind kind;

  final Category? category;
  final PrefillCategory categoryHold;

  /// The source; null follows the default.
  final String? walletId;

  /// Null keeps the moment the screen opens.
  final DateTime? at;

  /// Saving goes back to the screen that opened it, with the new id, instead of to the Transactions tab.
  final bool returns;

  bool get isEmpty => amount == null && title.isEmpty && note.isEmpty && at == null;
}
