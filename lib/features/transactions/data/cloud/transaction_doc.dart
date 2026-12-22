import '../../../../core/firebase/cloud_write.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../domain/entities/transaction_place.dart';
import '../../domain/entities/transaction_record.dart';

/// `users/{uid}/transactions/{id}` ⇄ [TransactionRecord]; field names follow PLAN.md §3.
final class TransactionDoc {
  static const String monthKey = 'monthKey';
  static const String kind = 'type';
  static const String amount = 'amount';
  static const String categoryId = 'categoryId';
  static const String categoryName = 'categoryName';
  static const String categoryIcon = 'categoryIcon';
  static const String categoryRole = 'categoryRole';
  static const String categoryTone = 'categoryTone';
  static const String walletId = 'walletId';
  static const String note = 'note';
  static const String title = 'title';
  static const String occurredAt = 'occurredAt';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
  static const String paidAt = 'paidAt';
  static const String status = 'status';
  static const String savedQrId = 'savedQrId';
  static const String billPhotoPath = 'billPhotoPath';
  static const String billThumbPath = 'billThumbPath';
  static const String platformId = 'platformId';
  static const String placeName = 'placeName';
  static const String latitude = 'latitude';
  static const String longitude = 'longitude';

  static final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  /// The fields the user edits; status, photo and fixed bill are left alone.
  static Map<String, Object?> editable(TransactionDraft draft, DateTime now) => <String, Object?>{
        monthKey: MonthUtils.keyOf(draft.occurredAt),
        kind: draft.kind.name,
        amount: draft.amount,
        categoryId: draft.categoryId,
        categoryName: draft.categoryName,
        categoryIcon: draft.categoryIcon,
        categoryRole: draft.categoryRole.name,
        categoryTone: draft.categoryTone,
        walletId: draft.walletId,
        note: draft.note,
        title: draft.title,
        platformId: draft.platformId,
        placeName: draft.place?.name,
        latitude: draft.place?.latitude,
        longitude: draft.place?.longitude,
        occurredAt: CloudTime.write(draft.occurredAt),
        updatedAt: CloudTime.write(now),
      };

  static Map<String, Object?> create(TransactionDraft draft, DateTime now) => <String, Object?>{
        ...editable(draft, now),
        createdAt: CloudTime.write(now),
        status: draft.status.name,
        savedQrId: draft.savedQrId,
        billPhotoPath: null,
        billThumbPath: null,
      };

  static TransactionRecord read(String id, Map<String, Object?> data) => TransactionRecord(
        id: id,
        kind: CategoryKind.values.byName(data[kind]! as String),
        amount: (data[amount]! as num).toInt(),
        categoryId: data[categoryId]! as String,
        categoryName: data[categoryName] as String? ?? '',
        categoryIcon: data[categoryIcon] as String? ?? '',
        categoryRole: CategoryRole.values.asNameMap()[data[categoryRole]] ?? CategoryRole.spending,
        walletId: data[walletId] as String? ?? '',
        note: data[note] as String? ?? '',
        title: data[title] as String? ?? '',
        occurredAt: CloudTime.readOr(data[occurredAt], _epoch),
        status: TransactionStatus.values.asNameMap()[data[status]] ?? TransactionStatus.paid,
        savedQrId: data[savedQrId] as String?,
        categoryTone: (data[categoryTone] as num?)?.toInt(),
        billPhotoPath: data[billPhotoPath] as String?,
        billThumbPath: data[billThumbPath] as String?,
        platformId: data[platformId] as String?,
        place: TransactionPlace.of(data[placeName] as String?, (data[latitude] as num?)?.toDouble(), (data[longitude] as num?)?.toDouble()),
      );

  static DateTime occurredOf(Map<String, Object?> data) => CloudTime.readOr(data[occurredAt], _epoch);

  /// The tie-break when two share `occurredAt`: newer `createdAt` first, as the local query orders.
  static DateTime createdOf(Map<String, Object?> data) => CloudTime.readOr(data[createdAt], _epoch);
}
