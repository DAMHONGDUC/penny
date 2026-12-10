import 'dart:typed_data';

import '../../../core/logging/app_logger.dart';
import '../../../core/utils/month_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/data/bill_photo_store.dart';
import '../../budget/data/budget_alert_service.dart';
import '../../categories/domain/entities/category.dart';
import '../../fixed_bills/data/bill_reminder_service.dart';
import '../../fixed_bills/data/repositories/local_saved_qr_repository.dart';
import '../domain/entities/transaction_record.dart';
import '../domain/repositories/transaction_repository.dart';

/// What happens around a save: the budget check, fixed bill periods, reminders and bill photos.
final class TransactionActions {
  const TransactionActions(this._transactions, this._budget, this._savedQrs, this._reminders, this._photos);

  final TransactionRepository _transactions;
  final BudgetAlertService _budget;
  final LocalSavedQrRepository _savedQrs;
  final BillReminderService _reminders;
  final BillPhotoStore _photos;

  /// Saves, then checks today's budget. Returns the new id.
  Future<String> add(TransactionDraft draft, {required List<Category> categories, required AppLocalizations l10n}) async {
    final String id = await _transactions.add(draft);
    final TransactionRecord? saved = await _transactions.get(id);

    if (saved != null) await _budget.afterSave(saved, categories: categories, l10n: l10n);

    return id;
  }

  /// Saves an edit from the detail screen, then checks today's budget again.
  Future<void> update(TransactionRecord record, TransactionDraft draft, {required List<Category> categories, required AppLocalizations l10n}) async {
    await _transactions.update(record.id, draft);
    AppLogger.info(LogFlow.transactions, 'transaction edited', <String, Object?>{
      'id': record.id,
      'amount': '${record.amount}→${draft.amount}',
      'category': '${record.categoryId}→${draft.categoryId}',
      'wallet': '${record.walletId}→${draft.walletId}',
      'month': '${MonthUtils.keyOf(record.occurredAt)}→${MonthUtils.keyOf(draft.occurredAt)}',
    });
    final TransactionRecord? saved = await _transactions.get(record.id);

    if (saved != null) await _budget.afterSave(saved, categories: categories, l10n: l10n);
  }

  /// "Đã trả": the pending payment becomes paid and its fixed bill period is done.
  Future<void> confirmPending(TransactionRecord record, {required AppLocalizations l10n}) async {
    await _transactions.confirm(record.id);
    final String? savedQrId = record.savedQrId;

    if (savedQrId != null) {
      await _savedQrs.markPaid(savedQrId, MonthUtils.keyOf(record.occurredAt), amount: record.amount);
      await _reminders.reschedule(l10n);
    }
    AppLogger.info(LogFlow.qr, 'pending confirmed', <String, Object?>{'id': record.id, 'savedQr': savedQrId});
  }

  /// "Không phải": the pending payment never happened.
  Future<void> rejectPending(TransactionRecord record) async {
    await delete(record);
    AppLogger.info(LogFlow.qr, 'pending rejected', <String, Object?>{'id': record.id});
  }

  Future<void> delete(TransactionRecord record) async {
    await _transactions.delete(record.id);
    await _photos.delete(<String?>[record.billPhotoPath, record.billThumbPath]);
  }

  Future<void> attachPhoto(TransactionRecord record, List<int> bytes) async {
    final BillPhotoPaths paths = await _photos.save(record.id, Uint8List.fromList(bytes));

    await _transactions.setBillPhoto(record.id, photoPath: paths.photoPath, thumbPath: paths.thumbPath);
    await _photos.delete(<String?>[record.billPhotoPath, record.billThumbPath]);
  }

  Future<void> removePhoto(TransactionRecord record) async {
    await _transactions.setBillPhoto(record.id, photoPath: null, thumbPath: null);
    await _photos.delete(<String?>[record.billPhotoPath, record.billThumbPath]);
  }
}
