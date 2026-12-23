import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formats.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/platform/share_inbox.dart';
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

/// A receipt screenshot closes a pending payment: read on the device, matched by amount and time; kept as the bill photo
/// while those are on.
abstract final class ReceiptIntake {
  static Future<void> fromPhoto(BuildContext context, WidgetRef ref) async {
    final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked == null || !context.mounted) return;
    await _process(context, ref, path: picked.path, isText: false);
  }

  /// A receipt shared from a bank app (PennyShare): a picture is read like a screenshot, text is parsed as it is.
  static Future<void> fromShared(BuildContext context, WidgetRef ref, String path) async {
    await _process(context, ref, path: path, isText: path.endsWith(ShareInbox.textExtension));
    try {
      await File(path).delete();
    } catch (error, stackTrace) {
      // The temp folder is the OS's to clear; a leftover file is never read twice.
      AppLogger.warning(LogFlow.receipts, 'shareInbox/deleteFile', 'shared photo not deleted after reading', <String, Object?>{'error': '$error', 'stack': '$stackTrace'});
    }
  }

  static Future<void> _process(BuildContext context, WidgetRef ref, {required String path, required bool isText}) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      final List<String> lines = isText ? await File(path).readAsLines() : await TextReader.read(path);
      final ParsedReceipt receipt = ReceiptParser.parse(lines);
      final int? amount = receipt.amount;
      final String? key = receipt.key;

      AppLogger.info(LogFlow.receipts, 'receipt/parse', 'receipt details recognised', <String, Object?>{'bank': receipt.bank, 'amount': amount, 'time': receipt.time?.toIso8601String(), 'key': key});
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

      AppLogger.info(LogFlow.receipts, 'receipt/match', 'receipt compared with pending payments', <String, Object?>{'pending': pending.length, 'matches': matches.length});
      if (!context.mounted) return;
      if (matches.isEmpty) {
        await _tell(context, l10n.receiptNoMatch(shown), failed: true);

        return;
      }
      final TransactionRecord? chosen = matches.length == 1 ? matches.single : await AppSheet(child: _PickSheet(records: matches)).show<TransactionRecord>(context);

      if (chosen == null) return;
      await ref.read(transactionActionsProvider).confirmPending(chosen, l10n: l10n);
      if (!isText && ref.read(billPhotosProvider)) await ref.read(transactionActionsProvider).attachPhoto(chosen, await File(path).readAsBytes(), toAlbum: ref.read(billAlbumProvider));
      if (key != null) await ref.read(receiptRepositoryProvider).record(receipt, key: key, transactionId: chosen.id);
      if (context.mounted) await _tell(context, l10n.receiptMatched(shown));
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.receipts, 'receipt/intake', 'could not process the shared receipt', error, stackTrace);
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
              label: record.displayTitle,
              subtitle: AppDateFormats.dayTime.format(record.occurredAt),
              emphasized: true,
              trailing: Text(MoneyUtils.format(record.amount), style: AppTypography.amount(palette)),
              onTap: () => context.pop(record),
            ),
        ],
      ),
    );
  }
}
