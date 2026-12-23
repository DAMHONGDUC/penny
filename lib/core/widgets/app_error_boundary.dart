import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';

/// The kit's error boundary with the app's words: around each screen, and once around the whole app.
class AppErrorBoundary extends StatelessWidget {
  const AppErrorBoundary({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // Null around the whole app, which sits above the router.
    final GoRouter? router = GoRouter.maybeOf(context);

    return SDErrorBoundary(
      title: l10n.screenErrorTitle,
      body: l10n.screenErrorBody,
      retryLabel: l10n.commonRetry,
      leaveLabel: l10n.commonBack,
      onLeave: router != null && router.canPop() ? router.pop : null,
      child: child,
    );
  }
}
