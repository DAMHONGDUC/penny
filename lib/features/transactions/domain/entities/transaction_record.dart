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
    this.categoryTone,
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

  /// The category's picked colour when saved; null follows [categoryIcon].
  final int? categoryTone;

  /// Relative to the app documents folder.
  final String? billPhotoPath;
  final String? billThumbPath;

  bool get isIncome => kind == CategoryKind.income;

  bool get isPending => status == TransactionStatus.pending;

  bool get hasBill => billPhotoPath != null;

  bool get isFixedBill => savedQrId != null;

  /// The editable fields as a draft, to change one and save the rest unchanged.
  TransactionDraft toDraft() => TransactionDraft(
        kind: kind,
        amount: amount,
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryRole: categoryRole,
        walletId: walletId,
        note: note,
        occurredAt: occurredAt,
        status: status,
        savedQrId: savedQrId,
        categoryTone: categoryTone,
      );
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
    this.categoryTone,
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
  final int? categoryTone;

  TransactionDraft copyWith({CategoryKind? kind, int? amount, String? walletId, String? note, DateTime? occurredAt}) => TransactionDraft(
        kind: kind ?? this.kind,
        amount: amount ?? this.amount,
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryRole: categoryRole,
        walletId: walletId ?? this.walletId,
        note: note ?? this.note,
        occurredAt: occurredAt ?? this.occurredAt,
        status: status,
        savedQrId: savedQrId,
        categoryTone: categoryTone,
      );

  /// The draft moved to another category, taking that category's kind with it.
  TransactionDraft withCategory(String id, String name, String icon, CategoryRole role, CategoryKind categoryKind, {int? tone}) => TransactionDraft(
        kind: categoryKind,
        amount: amount,
        categoryId: id,
        categoryName: name,
        categoryIcon: icon,
        categoryRole: role,
        walletId: walletId,
        note: note,
        occurredAt: occurredAt,
        status: status,
        savedQrId: savedQrId,
        categoryTone: tone,
      );
}

/// A wallet the money is paid from.
final class Wallet {
  const Wallet({required this.id, required this.name});

  final String id;
  final String name;
}
