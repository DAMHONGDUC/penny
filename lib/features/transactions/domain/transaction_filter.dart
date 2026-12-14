import '../../../core/constants/vietnamese_text.dart';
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
    final String needle = fold(query.trim());

    return needle.isEmpty || fold(record.note).contains(needle) || fold(record.title).contains(needle) || fold(record.categoryName).contains(needle);
  }

  List<TransactionRecord> apply(List<TransactionRecord> records) => records.where(matches).toList();

  static final Map<String, String> _plain = <String, String>{
    for (final MapEntry<String, String> entry in VietnameseText.accents.entries)
      for (final String accented in entry.value.split('')) accented: entry.key,
  };

  static String fold(String text) => text.toLowerCase().split('').map((String c) => _plain[c] ?? c).join();
}
