import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/ai/domain/ai_budget.dart';

void main() {
  late DateTime now;
  late AiBudget budget;

  setUp(() {
    now = DateTime(2026, 12, 23, 9);
    budget = AiBudget(now: () => now);
  });

  test('ten questions a minute, then none until the minute has passed', () {
    for (int i = 0; i < AiBudget.perMinute; i++) {
      budget.take();
    }
    expect(budget.take, throwsA(isA<AiBudgetSpent>()));
    now = now.add(const Duration(minutes: 1));
    expect(budget.take, returnsNormally);
  });

  test('sixty questions an hour, however slowly they come', () {
    for (int i = 0; i < AiBudget.perHour; i++) {
      budget.take();
      now = now.add(const Duration(seconds: 30));
    }
    expect(budget.take, throwsA(isA<AiBudgetSpent>()));
    now = now.add(const Duration(minutes: 31));
    expect(budget.take, returnsNormally);
  });
}
