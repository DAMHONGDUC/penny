import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/money_utils.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../domain/csv_export.dart';

/// A printable report: title, range, totals and one table row per transaction, in Be Vietnam Pro so accents render.
final class PdfExport {
  static const String regularFont = 'assets/fonts/BeVietnamPro-Regular.ttf';
  static const String boldFont = 'assets/fonts/BeVietnamPro-SemiBold.ttf';
  static const double titleSize = 18;
  static const double bodySize = 9;
  static const double gap = 12;
  static final DateFormat _date = DateFormat('dd/MM/yyyy HH:mm');

  static Future<Uint8List> build({
    required List<TransactionRecord> records,
    required ExportLabels labels,
    required String title,
    required String rangeText,
    required String currencySuffix,
  }) async {
    final pw.Font regular = pw.Font.ttf(await rootBundle.load(regularFont));
    final pw.Font bold = pw.Font.ttf(await rootBundle.load(boldFont));
    final pw.Document document = pw.Document(theme: pw.ThemeData.withFont(base: regular, bold: bold));
    final List<TransactionRecord> sorted = <TransactionRecord>[...records]..sort((TransactionRecord a, TransactionRecord b) => a.occurredAt.compareTo(b.occurredAt));
    final int income = sorted.where((TransactionRecord r) => r.isIncome).fold(0, (int s, TransactionRecord r) => s + r.amount);
    final int expense = sorted.where((TransactionRecord r) => !r.isIncome).fold(0, (int s, TransactionRecord r) => s + r.amount);
    final pw.TextStyle body = const pw.TextStyle(fontSize: bodySize);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context _) => <pw.Widget>[
          pw.Text(title, style: pw.TextStyle(fontSize: titleSize, font: bold)),
          pw.Text(rangeText, style: body),
          pw.SizedBox(height: gap),
          pw.Text('${labels.income}: ${MoneyUtils.format(income)}$currencySuffix    ${labels.expense}: ${MoneyUtils.format(expense)}$currencySuffix', style: body),
          pw.SizedBox(height: gap),
          pw.TableHelper.fromTextArray(
            headers: labels.columns,
            headerStyle: pw.TextStyle(fontSize: bodySize, font: bold),
            cellStyle: body,
            cellAlignments: <int, pw.Alignment>{3: pw.Alignment.centerRight},
            data: <List<String>>[
              for (final TransactionRecord r in sorted)
                <String>[
                  _date.format(r.occurredAt),
                  r.isIncome ? labels.income : labels.expense,
                  r.categoryName,
                  MoneyUtils.signed(r.amount, isIncome: r.isIncome),
                  labels.walletNames[r.walletId] ?? r.walletId,
                  r.exportText,
                ],
            ],
          ),
        ],
      ),
    );

    return document.save();
  }
}
