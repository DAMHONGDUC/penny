import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/utils/date_spans.dart';

void main() {
  final DateTime today = DateTime(2026, 12, 10);

  test('a past month runs to its last day; this month stops at today', () {
    expect(DateSpans.month(2026, 11, today), (DateTime(2026, 11), DateTime(2026, 11, 30)));
    expect(DateSpans.month(2026, 12, today), (DateTime(2026, 12), today));
  });

  test('a whole month or year is recognised, any other span is not', () {
    expect(DateSpans.monthOf(DateTime(2026, 2), DateTime(2026, 2, 28), today), DateTime(2026, 2));
    expect(DateSpans.monthOf(DateTime(2026, 2), DateTime(2026, 2, 27), today), isNull);
    expect(DateSpans.yearOf(DateTime(2025), DateTime(2025, 12, 31), today), 2025);
    expect(DateSpans.yearOf(DateTime(2026), today, today), 2026);
    expect(DateSpans.yearOf(DateTime(2026, 12), today, today), isNull);
  });

  test('a span is compared with the month or year before, else as many days before', () {
    expect(DateSpans.before(DateTime(2026, 12), today, today), (DateTime(2026, 11), DateTime(2026, 11, 30)));
    expect(DateSpans.before(DateTime(2025), DateTime(2025, 12, 31), today), (DateTime(2024), DateTime(2024, 12, 31)));
    expect(DateSpans.before(DateTime(2026, 12, 5), DateTime(2026, 12, 8), today), (DateTime(2026, 12, 1), DateTime(2026, 12, 4)));
  });
}
