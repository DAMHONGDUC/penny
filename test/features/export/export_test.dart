import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/export/domain/csv_export.dart';
import 'package:penny/features/export/domain/export_range.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

void main() {
  const ExportLabels labels = ExportLabels(
    columns: <String>['Ngày', 'Loại', 'Danh mục', 'Số tiền', 'Nguồn tiền', 'Ghi chú'],
    expense: 'Chi',
    income: 'Thu',
    walletNames: <String, String>{'cash': 'Tiền mặt'},
  );

  TransactionRecord record(String id, int amount, DateTime at, {CategoryKind kind = CategoryKind.expense, String note = ''}) => TransactionRecord(
        id: id,
        kind: kind,
        amount: amount,
        categoryId: 'food',
        categoryName: 'Ăn uống',
        categoryIcon: 'food',
        categoryRole: CategoryRole.spending,
        walletId: 'cash',
        note: note,
        occurredAt: at,
      );

  test('CSV starts with a BOM, keeps Vietnamese, signs amounts and sorts oldest first', () {
    final String csv = CsvExport.build(<TransactionRecord>[
      record('b', 18000000, DateTime(2026, 12, 5, 9), kind: CategoryKind.income),
      record('a', 85000, DateTime(2026, 12, 1, 12, 30), note: 'Phở'),
    ], labels);
    final List<String> lines = csv.substring(1).split(CsvExport.lineEnd);

    expect(csv.startsWith(CsvExport.bom), isTrue);
    expect(lines.first, 'Ngày,Loại,Danh mục,Số tiền,Nguồn tiền,Ghi chú');
    expect(lines[1], '2026-12-01 12:30,Chi,Ăn uống,-85000,Tiền mặt,Phở');
    expect(lines[2], '2026-12-05 09:00,Thu,Ăn uống,18000000,Tiền mặt,');
  });

  test('commas, quotes and line breaks are quoted', () {
    expect(CsvExport.escape('a, b'), '"a, b"');
    expect(CsvExport.escape('say "hi"'), '"say ""hi"""');
    expect(CsvExport.escape('two\nlines'), '"two\nlines"');
    expect(CsvExport.escape('plain'), 'plain');
  });

  test('ranges: last month across a year, three months, this year', () {
    final DateTime now = DateTime(2027, 1, 15);

    expect(ExportRanges.of(ExportRange.lastMonth, now).start, DateTime(2026, 12));
    expect(ExportRanges.of(ExportRange.lastMonth, now).end, DateTime(2027, 1));
    expect(ExportRanges.of(ExportRange.threeMonths, now).start, DateTime(2026, 11));
    expect(ExportRanges.of(ExportRange.thisYear, now).end, DateTime(2028));
  });
}
