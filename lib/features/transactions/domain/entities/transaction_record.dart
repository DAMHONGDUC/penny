import '../../../categories/domain/enums/category_enums.dart';

/// One expense or income, with the category as it was when saved.
final class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.kind,
    required this.amount,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryRole,
    required this.walletId,
    required this.note,
    required this.occurredAt,
  });

  final String id;
  final CategoryKind kind;

  /// Whole đồng, always positive; [kind] gives the sign.
  final int amount;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final CategoryRole categoryRole;
  final String walletId;
  final String note;
  final DateTime occurredAt;

  bool get isIncome => kind == CategoryKind.income;
}

/// What the user fills in on the add screen.
final class TransactionDraft {
  const TransactionDraft({
    required this.kind,
    required this.amount,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryRole,
    required this.walletId,
    required this.note,
    required this.occurredAt,
  });

  final CategoryKind kind;
  final int amount;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final CategoryRole categoryRole;
  final String walletId;
  final String note;
  final DateTime occurredAt;
}

/// A wallet the money is paid from.
final class Wallet {
  const Wallet({required this.id, required this.name});

  final String id;
  final String name;
}
