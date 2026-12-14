import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// Home's bell: opens the Notifications screen and wears the number of unread ones.
/// A notice that fell due while the app was away is counted when it comes back.
class InboxBell extends ConsumerStatefulWidget {
  const InboxBell({super.key});

  @override
  ConsumerState<InboxBell> createState() => _InboxBellState();
}

class _InboxBellState extends ConsumerState<InboxBell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    ref
      ..invalidate(inboxUnreadProvider)
      ..invalidate(inboxEntriesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int unread = ref.watch(inboxUnreadProvider).value ?? 0;

    return AppRoundButton(
      icon: AppIcons.bell,
      label: unread > 0 ? '${l10n.notifTitle}, ${l10n.notifUnreadCount(unread)}' : l10n.notifTitle,
      badge: unread,
      onTap: () => context.push(AppRoutes.notifications),
    );
  }
}
