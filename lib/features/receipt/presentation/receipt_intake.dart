import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/platform/text_reader.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/providers.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../domain/parsed_receipt.dart';
import '../domain/receipt_matcher.dart';
import '../domain/receipt_parser.dart';
import '../providers.dart';

/// A receipt screenshot closes a pending payment: read on the device, matched by amount and time, kept as the bill photo.
abstract final class ReceiptIntake {
  static Future<void> fromPhoto(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked == null || !context.mounted) return;
    try {
      final ParsedReceipt receipt = ReceiptParser.parse(await TextReader.read(picked.path));
      final int? amount = receipt.amount;
      final String? key = receipt.key;

      AppLogger.info(LogFlow.receipts, 'receipt parsed', <String, Object?>{'bank': receipt.bank, 'amount': amount, 'time': receipt.time?.toIso8601String(), 'key': key});
      if (amount == null) {
        if (context.mounted) await _tell(context, l10n.receiptNoAmount, failed: true);

        return;
      }
      if (key != null && await ref.read(receiptRepositoryProvider).used(key)) {
        if (context.mounted) await _tell(context, l10n.receiptUsed, failed: true);

        return;
      }
      final List<TransactionRecord> pending = await ref.read(transactionRepositoryProvider).watchPending().first;
      final List<TransactionRecord> matches = ReceiptMatcher.match(receipt, pending, DateTime.now());
      final String shown = '${MoneyUtils.format(amount)}${l10n.currencySuffix}';

      AppLogger.info(LogFlow.receipts, 'receipt matches', <String, Object?>{'pending': pending.length, 'matches': matches.length});
      if (!context.mounted) return;
      if (matches.isEmpty) {
        await _tell(context, l10n.receiptNoMatch(shown), failed: true);

        return;
      }
      final TransactionRecord? chosen = matches.length == 1 ? matches.single : await AppSheet(child: _PickSheet(records: matches)).show<TransactionRecord>(context);

      if (chosen == null) return;
      await ref.read(transactionActionsProvider).confirmPending(chosen, l10n: l10n);
      await ref.read(transactionActionsProvider).attachPhoto(chosen, await picked.readAsBytes(), toAlbum: ref.read(billAlbumProvider));
      if (key != null) await ref.read(receiptRepositoryProvider).record(receipt, key: key, transactionId: chosen.id);
      if (context.mounted) await _tell(context, l10n.receiptMatched(shown));
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.receipts, 'receipt intake failed', error, stackTrace);
      if (context.mounted) await _tell(context, l10n.commonFailed, failed: true);
    }
  }

  static Future<void> _tell(BuildContext context, String message, {bool failed = false}) async {
    await (failed ? AppMotion.failure() : AppMotion.success());
    if (context.mounted) AppNotice(message: message, kind: failed ? AppNoticeKind.error : AppNoticeKind.success).show(context);
  }
}

/// Several pending payments share the amount: the user picks the one the receipt is for.
class _PickSheet extends StatelessWidget {
  const _PickSheet({required this.records});

  static final DateFormat _at = DateFormat('HH:mm · dd/MM');

  final List<TransactionRecord> records;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.h16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20),
            child: Text(l10n.receiptPickTitle, style: AppTypography.title(palette)),
          ),
          SizedBox(height: AppSpacing.h8),
          for (final TransactionRecord record in records)
            AppRow(
              label: record.note.isEmpty ? record.categoryName : record.note,
              subtitle: _at.format(record.occurredAt),
              emphasized: true,
              trailing: Text(MoneyUtils.format(record.amount), style: AppTypography.amount(palette)),
              onTap: () => context.pop(record),
            ),
        ],
      ),
    );
  }
}
