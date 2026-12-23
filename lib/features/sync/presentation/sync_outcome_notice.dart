import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/sync_state.dart';

/// Tells the user how a sync they started ended; one they cancelled says nothing.
abstract final class SyncOutcomeNotice {
  static void show(BuildContext context, SyncOutcome outcome) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? message = switch (outcome) {
      SyncOutcome.synced => l10n.syncDone,
      SyncOutcome.cancelled => null,
      SyncOutcome.offline => l10n.syncOffline,
      SyncOutcome.needsSignIn => l10n.syncSignInAgain,
      SyncOutcome.needsBiometrics => l10n.syncNeedsBiometrics,
      SyncOutcome.failed => l10n.commonFailed,
    };

    if (message == null) return;
    if (outcome != SyncOutcome.synced) unawaited(AppMotion.failure());
    AppNotice(message: message, kind: outcome == SyncOutcome.synced ? AppNoticeKind.success : AppNoticeKind.error).show(context);
  }
}
