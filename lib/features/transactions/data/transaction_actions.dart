import 'dart:async';
import 'dart:typed_data';

import '../../../core/logging/app_logger.dart';
import '../../../core/utils/month_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/data/bill_album.dart';
import '../../bills/data/bill_photo_store.dart';
import '../../budget/data/budget_alert_service.dart';
import '../../categories/domain/entities/category.dart';
import '../../fixed_bills/data/bill_reminder_service.dart';
import '../../fixed_bills/domain/reminder_planner.dart';
import '../../notifications/data/inbox_notes.dart';
import '../../fixed_bills/domain/saved_qr_repository.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../domain/entities/transaction_record.dart';
import '../domain/repositories/transaction_repository.dart';
import 'place_tagger.dart';

/// What happens around a save: the budget check, fixed bill periods, reminders and bill photos.
final class TransactionActions {
  const TransactionActions(this._transactions, this._budget, this._savedQrs, this._reminders, this._photos, this._album, {this.inbox, this.places});

  final TransactionRepository _transactions;
  final BudgetAlertService _budget;
  final SavedQrRepository _savedQrs;
  final BillReminderService _reminders;
  final BillPhotoStore _photos;
  final BillAlbum _album;
  final InboxNotes? inbox;
  final PlaceTagger? places;

  /// Saves, notes the place on its own time, then checks today's budget. Returns the new id.
  /// Off [locate] for a save made from a notification, with the phone maybe far from where it was paid.
  Future<String> add(TransactionDraft draft, {required List<Category> categories, required AppLocalizations l10n, bool locate = true}) async {
    final String id = await _transactions.add(draft);

    if (locate) unawaited(places?.tag(id, draft.occurredAt, language: l10n.localeName));
    final TransactionRecord? saved = await _transactions.get(id);

    if (saved != null) {
      await inbox?.saved(saved, l10n);
      await _budget.afterSave(saved, categories: categories, l10n: l10n);
    }

    return id;
  }

  /// Saves an edit from the detail screen, then checks today's budget again.
  Future<void> update(TransactionRecord record, TransactionDraft draft, {required List<Category> categories, required AppLocalizations l10n}) async {
    await _transactions.update(record.id, draft);
    AppLogger.info(LogFlow.transactions, 'transaction/edit', 'user edited the transaction', <String, Object?>{
      'id': record.id,
      'amount': '${record.amount}→${draft.amount}',
      'category': '${record.categoryId}→${draft.categoryId}',
      'wallet': '${record.walletId}→${draft.walletId}',
      'month': '${MonthUtils.keyOf(record.occurredAt)}→${MonthUtils.keyOf(draft.occurredAt)}',
    });
    final TransactionRecord? saved = await _transactions.get(record.id);

    if (saved != null) await _budget.afterSave(saved, categories: categories, l10n: l10n);
  }

  /// "Paid": the pending payment becomes paid and its fixed bill period is done.
  Future<void> confirmPending(TransactionRecord record, {required AppLocalizations l10n}) async {
    await _transactions.confirm(record.id);
    await inbox?.confirmed(record, l10n);
    final String? savedQrId = record.savedQrId;

    if (savedQrId != null) {
      await _savedQrs.markPaid(savedQrId, MonthUtils.keyOf(record.occurredAt), amount: record.amount);
      await _reminders.reschedule(l10n);
    }
    AppLogger.info(LogFlow.qr, 'pending/confirm', 'pending payment confirmed as paid', <String, Object?>{'id': record.id, 'savedQr': savedQrId});
  }

  /// "Paid" on a bill reminder: records the saved amount as paid today and closes [period].
  /// False when the bill asks for its amount each time, or its category is gone: the app opens the QR confirm instead.
  Future<bool> payBillFromNotice(String savedQrId, String period, {required List<Category> categories, required AppLocalizations l10n}) async {
    final SavedQr? bill = await _savedQrs.get(savedQrId);
    final int? amount = bill == null || bill.amountMode == AmountMode.ask ? null : bill.amount;
    final Category? category = categories.where((Category c) => c.id == bill?.categoryId).firstOrNull;

    if (bill == null || amount == null || amount <= 0 || category == null) {
      AppLogger.special(LogFlow.fixedBills, 'notice/openApp', '"paid" tapped on a notification, the app has to finish it', <String, Object?>{'id': savedQrId, 'found': bill != null, 'amount': amount});

      return false;
    }
    final String? paid = bill.lastPaidPeriod;

    if (paid != null && paid.compareTo(period) >= 0) {
      AppLogger.special(LogFlow.fixedBills, 'notice/alreadyPaid', '"paid" tapped on a notification, but the period is already paid', <String, Object?>{'id': savedQrId, 'period': period});

      return true;
    }
    await add(
      TransactionDraft(
        kind: category.kind,
        amount: amount,
        categoryId: category.id,
        categoryName: category.name,
        categoryIcon: category.iconKey,
        categoryRole: category.role,
        categoryTone: category.tone,
        walletId: bill.walletId,
        note: bill.description,
        title: bill.name,
        occurredAt: DateTime.now(),
        savedQrId: bill.id,
      ),
      categories: categories,
      l10n: l10n,
      locate: false,
    );
    await _savedQrs.markPaid(bill.id, period, amount: amount);
    await _reminders.reschedule(l10n);
    AppLogger.info(LogFlow.fixedBills, 'notice/markPaid', 'fixed item paid from a notification', <String, Object?>{'id': savedQrId, 'period': period, 'amount': amount});

    return true;
  }

  /// "Paid" on the pay screen: the payment is recorded as made, no bank app, and [bill]'s next unpaid period is closed.
  /// The amount is this period's: a `last`-mode bill remembers it, a `fixed` one keeps its own.
  Future<String> payBillNow(TransactionDraft draft, SavedQr bill, {required List<Category> categories, required AppLocalizations l10n}) async {
    final String id = await add(draft, categories: categories, l10n: l10n);
    final DateTime? due = ReminderPlanner.nextUnpaidDue(bill, draft.occurredAt);
    final String period = MonthUtils.keyOf(due ?? draft.occurredAt);

    await _savedQrs.markPaid(bill.id, period, amount: draft.amount);
    await _reminders.reschedule(l10n);
    AppLogger.info(LogFlow.fixedBills, 'payment/payWithoutBank', 'fixed item paid without opening a bank', <String, Object?>{'id': bill.id, 'period': period, 'amount': draft.amount, 'transaction': id});

    return id;
  }

  /// Takes back the last period marked paid: its transaction goes and the bill is unpaid again, reminders planned anew.
  Future<SavedQr> undoBillPaid(SavedQr bill, {required AppLocalizations l10n}) async {
    final TransactionRecord? last = await _transactions.latestForBill(bill.id);
    final SavedQr undone = bill.unpaidLast();

    if (last != null) await delete(last);
    await _savedQrs.save(undone);
    await _reminders.reschedule(l10n);
    AppLogger.info(LogFlow.fixedBills, 'payment/undo', 'payment of the fixed item undone', <String, Object?>{
      'id': bill.id,
      'period': bill.lastPaidPeriod,
      'now': undone.lastPaidPeriod,
      'transaction': last?.id,
    });

    return undone;
  }

  /// "Not me": the pending payment never happened.
  Future<void> rejectPending(TransactionRecord record) async {
    await delete(record);
    AppLogger.info(LogFlow.qr, 'pending/reject', 'pending payment rejected and removed', <String, Object?>{'id': record.id});
  }

  Future<void> delete(TransactionRecord record) async {
    await _transactions.delete(record.id);
    await _photos.delete(<String?>[record.billPhotoPath, record.billThumbPath]);
  }

  /// Keeps the photo with the transaction; [toAlbum] also copies it to the "Penny" album, dated at the
  /// transaction, unless this phone already added the same picture.
  Future<void> attachPhoto(TransactionRecord record, List<int> bytes, {bool toAlbum = false}) async {
    final Uint8List data = Uint8List.fromList(bytes);
    final BillPhotoPaths paths = await _photos.save(record.id, data);

    await _transactions.setBillPhoto(record.id, photoPath: paths.photoPath, thumbPath: paths.thumbPath);
    await _photos.delete(<String?>[record.billPhotoPath, record.billThumbPath]);
    if (!toAlbum) return;
    try {
      await _album.addOnce(data, record.occurredAt);
    } catch (error, stackTrace) {
      // The in-app copy is saved; a failed album copy never undoes it.
      AppLogger.error(LogFlow.bills, 'album/copy', 'could not copy the bill photo to the album', error, stackTrace, <String, Object?>{'transaction': record.id});
    }
  }

  Future<void> removePhoto(TransactionRecord record) async {
    await _transactions.setBillPhoto(record.id, photoPath: null, thumbPath: null);
    await _photos.delete(<String?>[record.billPhotoPath, record.billThumbPath]);
  }
}
