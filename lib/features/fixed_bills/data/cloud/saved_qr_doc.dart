import '../../../../core/firebase/cloud_write.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../domain/saved_qr.dart';

/// `saved_qrs/{id}` ⇄ [SavedQr] (PLAN.md §2.8); reminder offsets stay a list, not the local comma text.
final class SavedQrDoc {
  static const String kind = 'kind';
  static const String name = 'name';
  static const String description = 'description';
  static const String iconKey = 'icon';
  static const String payload = 'payload';
  static const String payeeName = 'payeeName';

  /// What [payeeName] was called before v5; still read from older documents.
  static const String legacyPayeeName = 'accountName';
  static const String amountMode = 'amountMode';
  static const String amount = 'amount';
  static const String categoryId = 'categoryId';
  static const String walletId = 'walletId';
  static const String repeat = 'repeat';
  static const String dueDay = 'dueDay';
  static const String dueDate = 'dueDate';
  static const String remindOn = 'remindOn';
  static const String remindOffsets = 'remindOffsets';
  static const String remindMinutes = 'remindAt';
  static const String remindOverdue = 'remindOverdue';
  static const String lastPaidPeriod = 'lastPaidMonth';
  static const String useCount = 'useCount';
  static const String createdAt = 'createdAt';

  static Map<String, Object?> write(SavedQr bill) => <String, Object?>{
        kind: bill.kind.name,
        name: bill.name,
        description: bill.description,
        iconKey: bill.iconKey,
        payload: bill.payload,
        payeeName: bill.payeeName,
        amountMode: bill.amountMode.name,
        amount: bill.amount,
        categoryId: bill.categoryId,
        walletId: bill.walletId,
        repeat: bill.repeat.name,
        dueDay: bill.dueDay,
        dueDate: CloudTime.write(bill.dueDate),
        remindOn: bill.remindOn,
        remindOffsets: bill.remindOffsets,
        remindMinutes: bill.remindMinutes,
        remindOverdue: bill.remindOverdue,
        lastPaidPeriod: bill.lastPaidPeriod,
        useCount: bill.useCount,
        createdAt: CloudTime.write(bill.createdAt),
      };

  static SavedQr read(String id, Map<String, Object?> data) => SavedQr(
        id: id,
        // Documents written before v10 have none: they are expenses.
        kind: CategoryKind.values.asNameMap()[data[kind]] ?? CategoryKind.expense,
        name: data[name] as String? ?? '',
        description: data[description] as String? ?? '',
        iconKey: data[iconKey] as String? ?? '',
        payload: data[payload] as String? ?? '',
        payeeName: data[payeeName] as String? ?? data[legacyPayeeName] as String? ?? '',
        amountMode: AmountMode.values.asNameMap()[data[amountMode]] ?? AmountMode.ask,
        amount: (data[amount] as num?)?.toInt(),
        categoryId: data[categoryId] as String? ?? '',
        walletId: data[walletId] as String? ?? '',
        repeat: BillRepeat.values.asNameMap()[data[repeat]] ?? BillRepeat.none,
        dueDay: (data[dueDay] as num?)?.toInt(),
        dueDate: CloudTime.read(data[dueDate]),
        remindOn: data[remindOn] as bool? ?? true,
        remindOffsets: ((data[remindOffsets] as List<Object?>?) ?? SavedQr.defaultOffsets).whereType<num>().map((num value) => value.toInt()).toList(),
        remindMinutes: (data[remindMinutes] as num?)?.toInt() ?? SavedQr.defaultRemindMinutes,
        remindOverdue: data[remindOverdue] as bool? ?? true,
        lastPaidPeriod: data[lastPaidPeriod] as String?,
        useCount: (data[useCount] as num?)?.toInt() ?? 0,
        createdAt: CloudTime.readOr(data[createdAt], DateTime.fromMillisecondsSinceEpoch(0)),
      );
}
