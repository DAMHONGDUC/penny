import '../../../../core/firebase/cloud_write.dart';
import '../../domain/saved_qr.dart';

/// `saved_qrs/{id}` ⇄ [SavedQr] (PLAN.md §2.8); reminder offsets stay a list, not the local comma text.
final class SavedQrDoc {
  static const String name = 'name';
  static const String iconKey = 'icon';
  static const String payload = 'payload';
  static const String bankBin = 'bankBin';
  static const String accountNumber = 'accountNo';
  static const String accountName = 'accountName';
  static const String amountMode = 'amountMode';
  static const String amount = 'amount';
  static const String categoryId = 'categoryId';
  static const String walletId = 'walletId';
  static const String repeat = 'repeat';
  static const String dueDay = 'dueDay';
  static const String dueDate = 'dueDate';
  static const String remindOffsets = 'remindOffsets';
  static const String remindMinutes = 'remindAt';
  static const String remindOverdue = 'remindOverdue';
  static const String lastPaidPeriod = 'lastPaidMonth';
  static const String useCount = 'useCount';
  static const String createdAt = 'createdAt';

  static Map<String, Object?> write(SavedQr bill) => <String, Object?>{
        name: bill.name,
        iconKey: bill.iconKey,
        payload: bill.payload,
        bankBin: bill.bankBin,
        accountNumber: bill.accountNumber,
        accountName: bill.accountName,
        amountMode: bill.amountMode.name,
        amount: bill.amount,
        categoryId: bill.categoryId,
        walletId: bill.walletId,
        repeat: bill.repeat.name,
        dueDay: bill.dueDay,
        dueDate: CloudTime.write(bill.dueDate),
        remindOffsets: bill.remindOffsets,
        remindMinutes: bill.remindMinutes,
        remindOverdue: bill.remindOverdue,
        lastPaidPeriod: bill.lastPaidPeriod,
        useCount: bill.useCount,
        createdAt: CloudTime.write(bill.createdAt),
      };

  static SavedQr read(String id, Map<String, Object?> data) => SavedQr(
        id: id,
        name: data[name] as String? ?? '',
        iconKey: data[iconKey] as String? ?? '',
        payload: data[payload] as String? ?? '',
        bankBin: data[bankBin] as String? ?? '',
        accountNumber: data[accountNumber] as String? ?? '',
        accountName: data[accountName] as String? ?? '',
        amountMode: AmountMode.values.asNameMap()[data[amountMode]] ?? AmountMode.ask,
        amount: (data[amount] as num?)?.toInt(),
        categoryId: data[categoryId] as String? ?? '',
        walletId: data[walletId] as String? ?? '',
        repeat: BillRepeat.values.asNameMap()[data[repeat]] ?? BillRepeat.none,
        dueDay: (data[dueDay] as num?)?.toInt(),
        dueDate: CloudTime.read(data[dueDate]),
        remindOffsets: ((data[remindOffsets] as List<Object?>?) ?? SavedQr.defaultOffsets).whereType<num>().map((num value) => value.toInt()).toList(),
        remindMinutes: (data[remindMinutes] as num?)?.toInt() ?? SavedQr.defaultRemindMinutes,
        remindOverdue: data[remindOverdue] as bool? ?? true,
        lastPaidPeriod: data[lastPaidPeriod] as String?,
        useCount: (data[useCount] as num?)?.toInt() ?? 0,
        createdAt: CloudTime.readOr(data[createdAt], DateTime.fromMillisecondsSinceEpoch(0)),
      );
}
