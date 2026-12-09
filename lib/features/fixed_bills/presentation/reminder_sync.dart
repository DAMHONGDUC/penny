import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/notifications/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// Starts notifications and rebuilds the bill reminders at launch and whenever the language changes,
/// so scheduled texts always match the app's language (PLAN.md §2.8 step 1).
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  Locale? _syncedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Locale locale = Localizations.localeOf(context);

    if (locale == _syncedFor) return;
    final bool first = _syncedFor == null;

    _syncedFor = locale;
    _sync(AppLocalizations.of(context), first: first);
  }

  Future<void> _sync(AppLocalizations l10n, {required bool first}) async {
    if (first) await ref.read(notificationGatewayProvider).start();
    await ref.read(billReminderServiceProvider).reschedule(l10n);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
