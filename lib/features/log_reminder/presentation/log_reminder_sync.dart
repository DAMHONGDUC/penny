import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/bootstrap/core_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/log_reminder.dart';
import '../providers.dart';

/// Reschedules the daily nudges at launch and whenever the user's choice or the language changes.
/// Draws nothing. Sample data never schedules anything.
class LogReminderSync extends ConsumerStatefulWidget {
  const LogReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LogReminderSync> createState() => _LogReminderSyncState();
}

class _LogReminderSyncState extends ConsumerState<LogReminderSync> {
  Object? _scheduledFor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LogReminder reminder = ref.watch(logReminderProvider);
    final bool demo = ref.watch(demoDataProvider);
    final Object key = (reminder, l10n.localeName, demo);

    if (!demo && key != _scheduledFor) {
      _scheduledFor = key;
      unawaited(ref.read(logReminderServiceProvider).reschedule(l10n, reminder));
    }

    return widget.child;
  }
}
