import '../../transactions/domain/entities/transaction_record.dart';
import 'parsed_receipt.dart';

/// Which pending payments a receipt can close (PLAN.md §1.1 #4): same amount, ±15 minutes around the printed time,
/// or within the last 24 hours when no time was read.
abstract final class ReceiptMatcher {
  static const Duration printedWindow = Duration(minutes: 15);
  static const Duration unprintedWindow = Duration(hours: 24);

  static List<TransactionRecord> match(ParsedReceipt receipt, List<TransactionRecord> pending, DateTime now) {
    final DateTime? printed = receipt.time;

    return <TransactionRecord>[
      for (final TransactionRecord record in pending)
        if (record.status == TransactionStatus.pending && record.amount == receipt.amount)
          if (printed == null ? !now.difference(record.occurredAt).isNegative && now.difference(record.occurredAt) <= unprintedWindow : record.occurredAt.difference(printed).abs() <= printedWindow) record,
    ];
  }
}
