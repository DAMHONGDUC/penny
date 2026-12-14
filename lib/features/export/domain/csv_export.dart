import 'package:intl/intl.dart';

import '../../transactions/domain/entities/transaction_record.dart';

/// Words the export writes, in the app's language.
final class ExportLabels {
  const ExportLabels({required this.columns, required this.expense, required this.income, required this.walletNames});

  /// Date, type, category, amount, wallet, title and description.
  final List<String> columns;
  final String expense;
  final String income;
  final Map<String, String> walletNames;
}

/// CSV that Excel and Numbers open with Vietnamese intact: UTF-8 with a BOM, CRLF, quoted where needed.
final class CsvExport {
  static const String bom = '﻿';
  static const String lineEnd = '\r\n';
  static final DateFormat _date = DateFormat('yyyy-MM-dd HH:mm');

  /// Oldest first; amounts are signed whole đồng without grouping so spreadsheets read them as numbers.
  static String build(List<TransactionRecord> records, ExportLabels labels) {
    final List<TransactionRecord> sorted = <TransactionRecord>[...records]..sort((TransactionRecord a, TransactionRecord b) => a.occurredAt.compareTo(b.occurredAt));
    final List<List<String>> rows = <List<String>>[
      labels.columns,
      for (final TransactionRecord r in sorted)
        <String>[
          _date.format(r.occurredAt),
          r.isIncome ? labels.income : labels.expense,
          r.categoryName,
          '${r.isIncome ? r.amount : -r.amount}',
          labels.walletNames[r.walletId] ?? r.walletId,
          r.exportText,
        ],
    ];

    return bom + rows.map((List<String> row) => row.map(escape).join(',')).join(lineEnd) + lineEnd;
  }

  static String escape(String value) {
    final bool quote = value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r');

    return quote ? '"${value.replaceAll('"', '""')}"' : value;
  }
}
