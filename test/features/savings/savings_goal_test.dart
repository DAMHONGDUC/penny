import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/notifications/notification_gateway.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/savings/data/savings_reminder_service.dart';
import 'package:penny/features/savings/domain/savings_goal.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/l10n/app_localizations.dart';

import '../../helpers/fake_notifications.dart';

TransactionRecord _record(String categoryId, String icon, {CategoryKind kind = CategoryKind.expense}) => TransactionRecord(
      id: categoryId,
      kind: kind,
      amount: 1000,
      categoryId: categoryId,
      categoryName: categoryId,
      categoryIcon: icon,
      categoryRole: CategoryRole.savings,
      walletId: 'cash',
      note: '',
      occurredAt: DateTime(2026, 12, 2),
    );

void main() {
  const SavingsGoal goal = SavingsGoal(target: 2000000, investTarget: 1000000, remindOn: true, remindMinutes: 20 * 60);

  group('SavingsPot', () {
    test('only Tiết kiệm counts as savings; Đầu tư goes to its own pot', () {
      expect(SavingsPot.savings.holds(_record('savings', 'savings')), isTrue);
      expect(SavingsPot.savings.holds(_record('invest', 'stock')), isFalse);
      expect(SavingsPot.invest.holds(_record('invest', 'stock')), isTrue);
      expect(SavingsPot.invest.holds(_record('savings', 'savings')), isFalse);
    });

    test('a category with the same icon counts; others and income do not', () {
      expect(SavingsPot.savings.holds(_record('my-piggy', 'savings')), isTrue);
      expect(SavingsPot.invest.holds(_record('my-gold', 'stock')), isTrue);
      expect(SavingsPot.ofCategory('car', 'car'), isNull);
      expect(SavingsPot.savings.holds(_record('savings', 'savings', kind: CategoryKind.income)), isFalse);
    });
  });

  group('SavingsGoal', () {
    test('met only when every target set is reached; an unset target never blocks', () {
      expect(goal.met(saved: 2500000, invested: 500000), isFalse);
      expect(goal.met(saved: 2000000, invested: 1000000), isTrue);
      expect(goal.copyWith(investTarget: 0).met(saved: 2000000, invested: 0), isTrue);
    });

    test('short of the targets: the days left of the first week, then next month\'s first week', () {
      final List<DateTime> times = goal.remindTimes(DateTime(2026, 12, 3, 9), met: false);

      expect(times.first, DateTime(2026, 12, 3, 20));
      expect(times.where((DateTime t) => t.month == 12), hasLength(5));
      expect(times.where((DateTime t) => t.year == 2027 && t.month == 1), hasLength(SavingsGoal.remindDays));
    });

    test('targets met: only next month', () {
      final List<DateTime> times = goal.remindTimes(DateTime(2026, 12, 3, 9), met: true);

      expect(times, hasLength(SavingsGoal.remindDays));
      expect(times.every((DateTime t) => t.month == 1 && t.year == 2027), isTrue);
    });

    test('no target or reminder off: nothing', () {
      expect(SavingsGoal.none.remindTimes(DateTime(2026, 12, 1), met: false), isEmpty);
      expect(goal.copyWith(remindOn: false).remindTimes(DateTime(2026, 12, 1), met: false), isEmpty);
    });
  });

  test('reschedule replaces the old reminders and never shows an amount', () async {
    final FakeNotificationGateway gateway = FakeNotificationGateway();
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('vi'));
    final SavingsReminderService service = SavingsReminderService(gateway);

    await service.reschedule(l10n, goal, met: false, now: DateTime(2026, 12, 1, 8));
    expect(gateway.scheduled, hasLength(14));

    await service.reschedule(l10n, goal, met: true, now: DateTime(2026, 12, 1, 8));
    expect(gateway.scheduled, hasLength(7));
    expect(gateway.scheduled.values.every((Notice n) => n.payload == NoticePayload.savings && !n.body.contains('2.000.000')), isTrue);

    await service.reschedule(l10n, goal.copyWith(remindOn: false), met: false, now: DateTime(2026, 12, 1, 8));
    expect(gateway.scheduled, isEmpty);
  });
}
