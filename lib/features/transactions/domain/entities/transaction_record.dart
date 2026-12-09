import '../../../categories/domain/enums/category_enums.dart';

/// `pending` is a QR payment the user has not confirmed yet; it already counts as spent.
enum TransactionStatus { paid, pending }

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
    this.status = TransactionStatus.paid,
    this.savedQrId,
    this.billPhotoPath,
    this.billThumbPath,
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
  final TransactionStatus status;

  /// The fixed bill this paid, if any.
  final String? savedQrId;

  /// Relative to the app documents folder.
  final String? billPhotoPath;
  final String? billThumbPath;

  bool get isIncome => kind == CategoryKind.income;

  bool get isPending => status == TransactionStatus.pending;

  bool get hasBill => billPhotoPath != null;
}

/// What the user fills in on the add or QR confirm screen.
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
    this.status = TransactionStatus.paid,
    this.savedQrId,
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
  final TransactionStatus status;
  final String? savedQrId;
}

/// A wallet the money is paid from.
final class Wallet {
  const Wallet({required this.id, required this.name});

  final String id;
  final String name;
}
