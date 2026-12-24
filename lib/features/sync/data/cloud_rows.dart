import '../../../core/db/app_database.dart';
import '../../transactions/data/cloud/wallet_doc.dart';
import '../../../core/firebase/cloud_write.dart';
import '../../budget/data/cloud/budget_doc.dart';
import '../../budget/domain/budget.dart';
import '../../categories/data/cloud/category_doc.dart';
import '../../fixed_bills/data/cloud/saved_qr_doc.dart';
import '../../fixed_bills/data/repositories/local_saved_qr_repository.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../../qr/data/cloud/merchant_doc.dart';
import '../../quick_note/data/cloud/note_message_doc.dart';
import '../../receipt/data/cloud/receipt_doc.dart';
import '../../transactions/data/cloud/transaction_doc.dart';

/// Drift rows ⇄ Firestore documents for moving data between the device and the cloud.
/// Field names are the cloud repositories' own, so moved data reads like data written in place.
abstract final class CloudRows {
  static final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  static Map<String, Object?> template(CategoryTemplateRow row) => <String, Object?>{
        CategoryDoc.name: row.name,
        CategoryDoc.iconKey: row.iconKey,
        CategoryDoc.kind: row.kind,
        CategoryDoc.role: row.role,
        CategoryDoc.sortOrder: row.sortOrder,
        CategoryDoc.inDailyBudget: row.inDailyBudget,
        CategoryDoc.hidden: row.hidden,
        CategoryDoc.tone: row.tone,
        CategoryDoc.secondary: row.secondary,
      };

  static CategoryTemplateRow templateRow(String id, Map<String, Object?> data) => CategoryTemplateRow(
        id: id,
        name: data[CategoryDoc.name] as String? ?? '',
        iconKey: data[CategoryDoc.iconKey] as String? ?? '',
        kind: data[CategoryDoc.kind] as String? ?? 'expense',
        role: data[CategoryDoc.role] as String? ?? 'spending',
        sortOrder: (data[CategoryDoc.sortOrder] as num?)?.toInt() ?? 0,
        inDailyBudget: data[CategoryDoc.inDailyBudget] as bool? ?? true,
        hidden: data[CategoryDoc.hidden] as bool? ?? false,
        tone: (data[CategoryDoc.tone] as num?)?.toInt(),
        secondary: CategoryDoc.readSecondary(id, data),
      );

  static Map<String, Object?> monthCategory(MonthCategoryRow row) => template(
        CategoryTemplateRow(
          id: row.id,
          name: row.name,
          iconKey: row.iconKey,
          kind: row.kind,
          role: row.role,
          sortOrder: row.sortOrder,
          inDailyBudget: row.inDailyBudget,
          hidden: row.hidden,
          tone: row.tone,
          secondary: row.secondary,
        ),
      );

  static MonthCategoryRow monthCategoryRow(String monthKey, String id, Map<String, Object?> data) {
    final CategoryTemplateRow category = templateRow(id, data);

    return MonthCategoryRow(
      monthKey: monthKey,
      id: id,
      name: category.name,
      iconKey: category.iconKey,
      kind: category.kind,
      role: category.role,
      sortOrder: category.sortOrder,
      inDailyBudget: category.inDailyBudget,
      hidden: category.hidden,
      tone: category.tone,
      secondary: category.secondary,
    );
  }

  static Map<String, Object?> month(MonthRow row) => <String, Object?>{CategoryDoc.initializedAt: CloudTime.write(row.initializedAt)};

  static MonthRow monthRow(String monthKey, Map<String, Object?> data) =>
      MonthRow(monthKey: monthKey, initializedAt: CloudTime.readOr(data[CategoryDoc.initializedAt], _epoch));

  static Map<String, Object?> transaction(TransactionRow row) => <String, Object?>{
        TransactionDoc.monthKey: row.monthKey,
        TransactionDoc.kind: row.kind,
        TransactionDoc.amount: row.amount,
        TransactionDoc.categoryId: row.categoryId,
        TransactionDoc.categoryName: row.categoryName,
        TransactionDoc.categoryIcon: row.categoryIcon,
        TransactionDoc.categoryRole: row.categoryRole,
        TransactionDoc.categoryTone: row.categoryTone,
        TransactionDoc.walletId: row.walletId,
        TransactionDoc.note: row.note,
        TransactionDoc.title: row.title,
        TransactionDoc.occurredAt: CloudTime.write(row.occurredAt),
        TransactionDoc.createdAt: CloudTime.write(row.createdAt),
        TransactionDoc.updatedAt: CloudTime.write(row.updatedAt),
        TransactionDoc.status: row.status,
        TransactionDoc.savedQrId: row.savedQrId,
        TransactionDoc.billPhotoPath: row.billPhotoPath,
        TransactionDoc.billThumbPath: row.billThumbPath,
        TransactionDoc.platformId: row.platformId,
        TransactionDoc.placeName: row.placeName,
        TransactionDoc.latitude: row.latitude,
        TransactionDoc.longitude: row.longitude,
      };

  static TransactionRow transactionRow(String id, Map<String, Object?> data) => TransactionRow(
        id: id,
        monthKey: data[TransactionDoc.monthKey] as String? ?? '',
        kind: data[TransactionDoc.kind] as String? ?? 'expense',
        amount: (data[TransactionDoc.amount] as num?)?.toInt() ?? 0,
        categoryId: data[TransactionDoc.categoryId] as String? ?? '',
        categoryName: data[TransactionDoc.categoryName] as String? ?? '',
        categoryIcon: data[TransactionDoc.categoryIcon] as String? ?? '',
        categoryRole: data[TransactionDoc.categoryRole] as String? ?? 'spending',
        categoryTone: (data[TransactionDoc.categoryTone] as num?)?.toInt(),
        walletId: data[TransactionDoc.walletId] as String? ?? '',
        note: data[TransactionDoc.note] as String? ?? '',
        title: data[TransactionDoc.title] as String? ?? '',
        occurredAt: TransactionDoc.occurredOf(data),
        createdAt: TransactionDoc.createdOf(data),
        updatedAt: CloudTime.readOr(data[TransactionDoc.updatedAt], TransactionDoc.createdOf(data)),
        status: data[TransactionDoc.status] as String? ?? 'paid',
        savedQrId: data[TransactionDoc.savedQrId] as String?,
        billPhotoPath: data[TransactionDoc.billPhotoPath] as String?,
        billThumbPath: data[TransactionDoc.billThumbPath] as String?,
        platformId: data[TransactionDoc.platformId] as String?,
        placeName: data[TransactionDoc.placeName] as String?,
        latitude: (data[TransactionDoc.latitude] as num?)?.toDouble(),
        longitude: (data[TransactionDoc.longitude] as num?)?.toDouble(),
      );

  static Map<String, Object?> wallet(WalletRow row) => <String, Object?>{
        WalletDoc.name: row.name,
        WalletDoc.sortOrder: row.sortOrder,
        WalletDoc.kind: row.kind,
        WalletDoc.creditOwed: row.creditOwed,
        WalletDoc.creditOwedAt: CloudTime.write(row.creditOwedAt),
        WalletDoc.hidden: row.hidden,
      };

  static WalletRow walletRow(String id, Map<String, Object?> data) => WalletRow(
        id: id,
        name: data[WalletDoc.name] as String? ?? id,
        sortOrder: (data[WalletDoc.sortOrder] as num?)?.toInt() ?? 0,
        kind: data[WalletDoc.kind] as String? ?? 'standard',
        creditOwed: (data[WalletDoc.creditOwed] as num?)?.toInt(),
        creditOwedAt: CloudTime.read(data[WalletDoc.creditOwedAt]),
        hidden: data[WalletDoc.hidden] as bool? ?? false,
      );

  static Map<String, Object?> savedQr(SavedQrRow row) => <String, Object?>{
        SavedQrDoc.kind: row.kind,
        SavedQrDoc.name: row.name,
        SavedQrDoc.description: row.description,
        SavedQrDoc.iconKey: row.iconKey,
        SavedQrDoc.payload: row.payload,
        SavedQrDoc.payeeName: row.payeeName,
        SavedQrDoc.amountMode: row.amountMode,
        SavedQrDoc.amount: row.amount,
        SavedQrDoc.categoryId: row.categoryId,
        SavedQrDoc.walletId: row.walletId,
        SavedQrDoc.repeat: row.repeat,
        SavedQrDoc.dueDay: row.dueDay,
        SavedQrDoc.dueDate: CloudTime.write(row.dueDate),
        SavedQrDoc.remindOn: row.remindOn,
        SavedQrDoc.remindOffsets: _offsets(row.remindOffsets),
        SavedQrDoc.remindMinutes: row.remindMinutes,
        SavedQrDoc.remindOverdue: row.remindOverdue,
        SavedQrDoc.lastPaidPeriod: row.lastPaidPeriod,
        SavedQrDoc.useCount: row.useCount,
        SavedQrDoc.createdAt: CloudTime.write(row.createdAt),
      };

  /// Through [SavedQrDoc.read], so the cloud defaults apply, then back to the local text form.
  static SavedQrRow savedQrRow(String id, Map<String, Object?> data) {
    final SavedQr bill = SavedQrDoc.read(id, data);

    return SavedQrRow(
      id: id,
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
      dueDate: bill.dueDate,
      remindOn: bill.remindOn,
      remindOffsets: bill.remindOffsets.join(LocalSavedQrRepository.offsetSeparator),
      remindMinutes: bill.remindMinutes,
      remindOverdue: bill.remindOverdue,
      lastPaidPeriod: bill.lastPaidPeriod,
      useCount: bill.useCount,
      createdAt: bill.createdAt,
    );
  }

  static Map<String, Object?> budget(BudgetSettingsRow? row, List<BudgetExcludedCategoryRow> excluded) => <String, Object?>{
        BudgetDoc.dailyAmount: row?.dailyAmount,
        BudgetDoc.excludedCategoryIds: excluded.map((BudgetExcludedCategoryRow e) => e.categoryId).toList()..sort(),
        BudgetDoc.notify: row?.notify ?? true,
        BudgetDoc.alertAt50: row?.alertAt50 ?? true,
        BudgetDoc.alertAt80: row?.alertAt80 ?? true,
        BudgetDoc.alertOver: row?.alertOver ?? true,
        BudgetDoc.hideAmounts: row?.hideAmounts ?? true,
      };

  static BudgetSettingsRow budgetRow(int id, Map<String, Object?> data) {
    final BudgetSettings settings = BudgetDoc.read(data);

    return BudgetSettingsRow(
      id: id,
      dailyAmount: settings.dailyAmount,
      notify: settings.notify,
      alertAt50: settings.alertAt50,
      alertAt80: settings.alertAt80,
      alertOver: settings.alertOver,
      hideAmounts: settings.hideAmounts,
    );
  }

  static List<BudgetExcludedCategoryRow> excludedRows(Map<String, Object?> data) =>
      BudgetDoc.read(data).excludedCategoryIds.map((String id) => BudgetExcludedCategoryRow(categoryId: id)).toList();

  static Map<String, Object?> alertDay(List<int> thresholds) => <String, Object?>{BudgetDoc.thresholds: thresholds};

  /// Alerts are one row per threshold locally and one document per day in the cloud.
  static Map<String, List<int>> alertsByDay(List<BudgetAlertRow> rows) {
    final Map<String, List<int>> days = <String, List<int>>{};

    for (final BudgetAlertRow row in rows) {
      (days[row.dayKey] ??= <int>[]).add(row.threshold);
    }

    return days;
  }

  static List<BudgetAlertRow> alertRows(String dayKey, Map<String, Object?> data) =>
      BudgetDoc.readThresholds(data).map((int threshold) => BudgetAlertRow(dayKey: dayKey, threshold: threshold)).toList();

  static Map<String, Object?> merchant(MerchantCategoryRow row) => <String, Object?>{
        MerchantDoc.name: row.displayName,
        MerchantDoc.lastCategoryId: row.categoryId,
        MerchantDoc.updatedAt: CloudTime.write(row.updatedAt),
      };

  static MerchantCategoryRow merchantRow(String key, Map<String, Object?> data) => MerchantCategoryRow(
        merchantKey: key,
        categoryId: data[MerchantDoc.lastCategoryId] as String? ?? '',
        displayName: data[MerchantDoc.name] as String? ?? '',
        updatedAt: CloudTime.readOr(data[MerchantDoc.updatedAt], _epoch),
      );

  static Map<String, Object?> receipt(ReceiptRow row) => <String, Object?>{
        ReceiptDoc.transactionId: row.transactionId,
        ReceiptDoc.amount: row.amount,
        ReceiptDoc.occurredAt: CloudTime.write(row.occurredAt),
        ReceiptDoc.source: row.source,
        ReceiptDoc.createdAt: CloudTime.write(row.createdAt),
      };

  static ReceiptRow receiptRow(String key, Map<String, Object?> data) => ReceiptRow(
        id: key,
        transactionId: data[ReceiptDoc.transactionId] as String? ?? '',
        amount: (data[ReceiptDoc.amount] as num?)?.toInt() ?? 0,
        occurredAt: CloudTime.read(data[ReceiptDoc.occurredAt]),
        source: data[ReceiptDoc.source] as String? ?? '',
        createdAt: CloudTime.readOr(data[ReceiptDoc.createdAt], _epoch),
      );

  static Map<String, Object?> quickNote(QuickNoteMessageRow row) => <String, Object?>{
        NoteMessageDoc.message: row.message,
        NoteMessageDoc.sentAt: CloudTime.write(row.sentAt),
        NoteMessageDoc.cards: row.cards,
      };

  static QuickNoteMessageRow quickNoteRow(String id, Map<String, Object?> data) => QuickNoteMessageRow(
        id: id,
        message: data[NoteMessageDoc.message] as String? ?? '',
        sentAt: CloudTime.readOr(data[NoteMessageDoc.sentAt], _epoch),
        cards: data[NoteMessageDoc.cards] as String? ?? '[]',
      );

  static List<int> _offsets(String text) =>
      text.isEmpty ? const <int>[] : text.split(LocalSavedQrRepository.offsetSeparator).map(int.parse).toList();
}
