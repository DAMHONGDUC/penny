import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';

/// What the add screen opens with, read by the app from a sentence or a bill; an empty field was not found.
final class AddPrefill {
  const AddPrefill({this.amount, this.title = '', this.note = '', this.kind = CategoryKind.expense, this.category, this.at, this.returns = false});

  final int? amount;
  final String title;
  final String note;
  final CategoryKind kind;

  /// Used while the title stays as given and the user's own history has nothing better.
  final Category? category;

  /// Null keeps the moment the screen opens.
  final DateTime? at;

  /// Saving goes back to the screen that opened it, with the new id, instead of to the Transactions tab.
  final bool returns;

  bool get isEmpty => amount == null && title.isEmpty && note.isEmpty && at == null;
}
