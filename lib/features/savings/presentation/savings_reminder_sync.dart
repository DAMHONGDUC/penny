import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/bootstrap/core_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/savings_goal.dart';
import '../providers.dart';

/// Reschedules the savings reminders whenever the goal, its reminder, whether it is met, or the language changes.
/// Draws nothing. Sample data never schedules anything.
class SavingsReminderSync extends ConsumerStatefulWidget {
  const SavingsReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SavingsReminderSync> createState() => _SavingsReminderSyncState();
}

class _SavingsReminderSyncState extends ConsumerState<SavingsReminderSync> {
  Object? _scheduledFor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SavingsGoal goal = ref.watch(savingsGoalProvider);
    final bool met = ref.watch(savingsMetProvider);
    final bool demo = ref.watch(demoDataProvider);
    // Only what changes the schedule: the amounts put in matter only as met or not.
    final Object key = (goal.target, goal.investTarget, goal.remindOn, goal.remindMinutes, met, l10n.localeName, demo);

    if (!demo && key != _scheduledFor) {
      _scheduledFor = key;
      unawaited(ref.read(savingsReminderServiceProvider).reschedule(l10n, goal, met: met));
    }

    return widget.child;
  }
}
