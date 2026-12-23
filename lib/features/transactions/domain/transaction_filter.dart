import '../../../core/penny_text_thinking/penny_text_thinking.dart';
import 'entities/transaction_record.dart';

/// What the search screen narrows by; an empty field matches everything.
final class TransactionFilter {
  const TransactionFilter({this.query = '', this.walletId, this.categoryId});

  final String query;
  final String? walletId;
  final String? categoryId;

  bool get isEmpty => query.trim().isEmpty && walletId == null && categoryId == null;

  /// Case and Vietnamese accents ignored, so a plain-letter search finds accented names.
  bool matches(TransactionRecord record) {
    if (walletId != null && record.walletId != walletId) return false;
    if (categoryId != null && record.categoryId != categoryId) return false;
    final String needle = TextFold.fold(query.trim());

    return needle.isEmpty || TextFold.fold(record.note).contains(needle) || TextFold.fold(record.title).contains(needle) || TextFold.fold(record.categoryName).contains(needle);
  }

  List<TransactionRecord> apply(List<TransactionRecord> records) => records.where(matches).toList();
}
