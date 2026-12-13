import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/budget/providers.dart';
import 'package:penny/features/home_widget/home_widget_updater.dart';
import 'package:penny/features/transactions/domain/entities/month_summary.dart';
import 'package:penny/l10n/app_localizations_vi.dart';

void main() {
  final AppLocalizationsVi l10n = AppLocalizationsVi();
  const MonthSummary summary = MonthSummary(income: 1000000, spent: 400000, savings: 0, cardPayments: 0);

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
    const MonthSummary red = MonthSummary(income: 0, spent: 50000, savings: 0, cardPayments: 0);

    expect(HomeWidgetValues.of(l10n, red, null)['leftOver'], isTrue);
  });
}
