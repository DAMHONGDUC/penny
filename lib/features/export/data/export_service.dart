import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/logging/app_logger.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/domain/repositories/transaction_repository.dart';
import '../domain/csv_export.dart';
import '../domain/export_range.dart';
import 'pdf_export.dart';

enum ExportFormat { csv, pdf }

/// Builds the file for a range and hands it to the share sheet; the temp folder is the OS's to clear.
final class ExportService {
  const ExportService(this._transactions);

  static final DateFormat _stamp = DateFormat('yyyyMMdd');

  final TransactionRepository _transactions;

  /// Returns how many transactions went out; zero means nothing was shared.
  Future<int> export({
    required ExportRange range,
    required ExportFormat format,
    required ExportLabels labels,
    required String title,
    required String rangeText,
    required String currencySuffix,
  }) async {
    final Map<String, Object?> logData = <String, Object?>{'range': range.name, 'format': format.name};

    try {
      final DateSpan span = ExportRanges.of(range, DateTime.now());
      final List<TransactionRecord> records = await _transactions.listBetween(span.start, span.end);

      if (records.isEmpty) {
        AppLogger.special(LogFlow.export, 'file/empty', 'nothing to export in this range', logData);

        return 0;
      }
      final Uint8List bytes = switch (format) {
        ExportFormat.csv => Uint8List.fromList(utf8.encode(CsvExport.build(records, labels))),
        ExportFormat.pdf => await PdfExport.build(records: records, labels: labels, title: title, rangeText: rangeText, currencySuffix: currencySuffix),
      };
      final Directory folder = await getTemporaryDirectory();
      final File file = File(p.join(folder.path, 'penny-${_stamp.format(span.start)}-${range.name}.${format.name}'));

      await file.writeAsBytes(bytes, flush: true);
      final ShareResult result = await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(file.path)]));

      AppLogger.info(LogFlow.export, 'file/create', 'export file created and shared', <String, Object?>{...logData, 'rows': records.length, 'bytes': bytes.length, 'status': result.status.name});

      return records.length;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.export, 'file/create', 'could not create the export file', error, stackTrace, logData);
      rethrow;
    }
  }
}
