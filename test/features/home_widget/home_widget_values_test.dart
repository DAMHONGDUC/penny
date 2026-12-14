import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/budget/providers.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/fixed_bills/domain/saved_qr.dart';
import 'package:penny/features/home_widget/home_widget_updater.dart';
import 'package:penny/features/transactions/domain/entities/month_summary.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/l10n/app_localizations_vi.dart';

void main() {
  final AppLocalizationsVi l10n = AppLocalizationsVi();
  const MonthSummary summary = MonthSummary(income: 1000000, spent: 400000, savings: 0);

  test('what is left and today go to the widget formatted', () {
    final Map<String, Object> values = HomeWidgetValues.of(l10n, summary, const TodayBudget(spent: 120000, limit: 300000));

    expect(values['left'], '600.000 đ');
    expect(values['today'], '120.000 / 300.000');
    expect(values['todayProgress'], closeTo(0.4, 0.001));
    expect(values['todayOver'], isFalse);
  });

  test('with no daily budget the widget gets no today numbers, and never a null', () {
    final Map<String, Object> values = HomeWidgetValues.of(l10n, summary, null);

    expect(values['today'], '');
    expect(values.containsKey('todayProgress'), isFalse);
  });

  test('a month in the red is marked over', () {
    const MonthSummary red = MonthSummary(income: 0, spent: 50000, savings: 0);

    expect(HomeWidgetValues.of(l10n, red, null)['leftOver'], isTrue);
  });

  group('richer widget', () {
    final DateTime now = DateTime(2026, 12, 15, 10);

    TransactionRecord record(String id, int amount, DateTime at, {CategoryKind kind = CategoryKind.expense, CategoryRole role = CategoryRole.spending}) =>
        TransactionRecord(id: id, kind: kind, amount: amount, categoryId: 'c', categoryName: 'Food', categoryIcon: 'food', categoryRole: role, walletId: 'w', note: '', occurredAt: at);

    SavedQr bill(String id, int dueDay, {String lastPaid = '2026-11'}) => SavedQr(
          id: id,
          name: 'Rent $id',
          iconKey: 'home',
          payload: '',
          payeeName: '',
          amountMode: AmountMode.fixed,
          amount: 5000000,
          categoryId: 'c',
          walletId: 'w',
          repeat: BillRepeat.monthly,
          dueDay: dueDay,
          lastPaidPeriod: lastPaid,
          createdAt: DateTime(2026, 1, 1),
        );

    test('the month carries days left, a per-day share and both totals', () {
      final Map<String, Object> values = HomeWidgetValues.of(l10n, summary, null, now: now);

      expect(values['daysLeft'], 'Còn 17 ngày');
      expect(values['perDay'], '35.294/ngày');
      expect(values['spent'], '−400.000');
      expect(values['income'], '+1.000.000');
    });

    test('the week chart puts spending per day, today last, scaled to the biggest day', () {
      final List<TransactionRecord> week = <TransactionRecord>[
        record('a', 100000, DateTime(2026, 12, 15, 9)),
        record('b', 50000, DateTime(2026, 12, 9, 9)),
        record('c', 900000, DateTime(2026, 12, 15, 8), kind: CategoryKind.income),
        record('d', 900000, DateTime(2026, 12, 15, 8), role: CategoryRole.savings),
      ];
      final List<double> bars = HomeWidgetValues.of(l10n, summary, null, week: week, now: now)['week']! as List<double>;

      expect(bars, <double>[0.5, 0, 0, 0, 0, 0, 1]);
    });

    test('Coming up lists unpaid items due within a week, overdue first, with a link to each', () {
      final List<SavedQr> bills = <SavedQr>[bill('late', 10), bill('soon', 18), bill('far', 28), bill('paid', 12, lastPaid: '2026-12')];
      final List<Map<String, Object>> due = HomeWidgetValues.of(l10n, summary, null, bills: bills, now: now)['due']! as List<Map<String, Object>>;

      expect(due.map((Map<String, Object> d) => d['title']), <String>['Rent late', 'Rent soon']);
      expect(due.first['overdue'], isTrue);
      expect(due.first['url'], 'penny://app/fixed-bill-detail?id=late');
    });

    test('Recent keeps three rows, signed, each opening its detail', () {
      final List<TransactionRecord> month = <TransactionRecord>[for (int i = 0; i < 5; i++) record('t$i', 1000, now)];
      final List<Map<String, Object>> recent = HomeWidgetValues.of(l10n, summary, null, recent: month, now: now)['recent']! as List<Map<String, Object>>;

      expect(recent, hasLength(3));
      expect(recent.first['amount'], '−1.000');
      expect(recent.first['url'], 'penny://app/transaction?id=t0');
    });
  });
}
