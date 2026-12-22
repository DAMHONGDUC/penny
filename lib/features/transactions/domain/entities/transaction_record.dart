import '../../../categories/domain/enums/category_enums.dart';
import 'transaction_place.dart';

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
    this.title = '',
    this.status = TransactionStatus.paid,
    this.savedQrId,
    this.categoryTone,
    this.billPhotoPath,
    this.billThumbPath,
    this.platformId,
    this.place,
  });

  final String id;
  final CategoryKind kind;

  /// Whole dong, always positive; [kind] gives the sign.
  final int amount;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final CategoryRole categoryRole;
  final String walletId;

  /// The description under the title.
  final String note;

  /// What the user calls it; empty before v11 and when left blank.
  final String title;
  final DateTime occurredAt;
  final TransactionStatus status;

  /// The fixed bill this paid, if any.
  final String? savedQrId;

  /// The category's picked colour when saved; null follows [categoryIcon].
  final int? categoryTone;

  /// Relative to the app documents folder.
  final String? billPhotoPath;
  final String? billThumbPath;

  /// The app it was bought on, by its id in TransactionPlatforms; null for none.
  final String? platformId;

  /// Where it was spent; null for none.
  final TransactionPlace? place;

  bool get isIncome => kind == CategoryKind.income;

  bool get isPending => status == TransactionStatus.pending;

  bool get hasBill => billPhotoPath != null;

  bool get isFixedBill => savedQrId != null;

  /// Title and description as one line, for the export's last column.
  String get exportText => <String>[title, note].where((String s) => s.isNotEmpty).join(' — ');

  /// What a list shows first: the title, else the description a record from before titles carries, else the category.
  String get displayTitle => title.isNotEmpty ? title : (note.isNotEmpty ? note : categoryName);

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
        title: title,
        occurredAt: occurredAt,
        status: status,
        savedQrId: savedQrId,
        categoryTone: categoryTone,
        platformId: platformId,
        place: place,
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
    this.title = '',
    this.status = TransactionStatus.paid,
    this.savedQrId,
    this.categoryTone,
    this.platformId,
    this.place,
  });

  final CategoryKind kind;
  final int amount;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final CategoryRole categoryRole;
  final String walletId;
  final String note;
  final String title;
  final DateTime occurredAt;
  final TransactionStatus status;
  final String? savedQrId;
  final int? categoryTone;
  final String? platformId;
  final TransactionPlace? place;

  /// [platform] and [place] are records, so null can be set: `(id: null)` clears it, leaving it out keeps it.
  TransactionDraft copyWith({
    CategoryKind? kind,
    int? amount,
    String? walletId,
    String? note,
    String? title,
    DateTime? occurredAt,
    ({String? id})? platform,
    ({TransactionPlace? value})? place,
  }) => TransactionDraft(
        kind: kind ?? this.kind,
        amount: amount ?? this.amount,
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryRole: categoryRole,
        walletId: walletId ?? this.walletId,
        note: note ?? this.note,
        title: title ?? this.title,
        occurredAt: occurredAt ?? this.occurredAt,
        status: status,
        savedQrId: savedQrId,
        categoryTone: categoryTone,
        platformId: platform == null ? platformId : platform.id,
        place: place == null ? this.place : place.value,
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
        title: title,
        occurredAt: occurredAt,
        status: status,
        savedQrId: savedQrId,
        categoryTone: tone,
        platformId: platformId,
        place: place,
      );
}

/// A wallet the money is paid from.
/// What a source of money is: an ordinary account, cash or e-wallet, or a credit card the user pays off.
enum WalletKind { standard, credit }

final class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    this.kind = WalletKind.standard,
    this.sortOrder = 0,
    this.creditOwed,
    this.creditOwedAt,
    this.hidden = false,
  });

  final String id;
  final String name;
  final WalletKind kind;
  final int sortOrder;

  /// A credit card's debt as the user last set it, and when; null until it is set.
  final int? creditOwed;
  final DateTime? creditOwedAt;

  /// Not offered when picking a source; a record that already uses it still shows it.
  final bool hidden;


  bool get isCredit => kind == WalletKind.credit;
}
