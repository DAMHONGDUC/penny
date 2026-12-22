import '../../../core/widgets/app_round_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formats.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_state.dart';
import '../../sync/presentation/sync_outcome_notice.dart';
import '../../sync/providers.dart';
import '../providers.dart';

/// The account part of Settings' account card, with no card of its own. The data always lives on the device; signing in with Google or Apple adds a
/// cloud copy that syncs every 6 hours and on "Sync now".
class AccountPanel extends ConsumerWidget {
  const AccountPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool signedIn = ref.watch(accountUidProvider).value != null;
    final SyncState sync = ref.watch(syncProvider);
    final bool running = sync.status == SyncStatus.running;
    final DateTime? lastAt = sync.lastAt;
    final String status = switch (sync.status) {
      SyncStatus.running => l10n.syncRunning,
      SyncStatus.needsUnlock => l10n.syncNeedsUnlock,
      SyncStatus.failed => l10n.syncFailed,
      SyncStatus.idle || SyncStatus.off => lastAt == null ? l10n.syncNever : l10n.syncLast(AppDateFormats.dayTime.format(lastAt)),
    };

    return Padding(
        padding: EdgeInsets.all(AppSpacing.w16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppRoundIcon(signedIn ? AppIcons.cloud : AppIcons.account),
                SizedBox(width: AppSpacing.w12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(signedIn ? l10n.accountSignedIn : l10n.accountTitle, style: AppTypography.bodyStrong(palette)),
                      Text(
                        signedIn ? status : l10n.accountSignedOutBody,
                        style: AppTypography.caption(palette).copyWith(color: sync.status == SyncStatus.failed && signedIn ? palette.danger : null),
                      ),
                      if (signedIn) Text(l10n.syncAuto, style: AppTypography.caption(palette)),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.h12),
            if (signedIn) ...<Widget>[
              AppButton(label: running ? l10n.syncRunning : l10n.syncNow, icon: AppIcons.cloud, onPressed: running ? null : () => _syncNow(context, ref)),
              SizedBox(height: AppSpacing.actionGap),
              AppButton(label: l10n.accountSignOut, variant: AppButtonVariant.secondary, onPressed: running ? null : () => _signOut(context, ref)),
            ] else
              AppButton(label: l10n.accountSignIn, onPressed: () => context.push(AppRoutes.signIn)),
          ],
        ),
    );
  }

  static Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SyncOutcome outcome = await ref.read(syncProvider.notifier).syncNow(l10n.lockReason);

    if (context.mounted) SyncOutcomeNotice.show(context, outcome);
  }

  static Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(
      title: l10n.accountSignOutTitle,
      body: l10n.accountSignOutBody,
      confirmLabel: l10n.accountSignOut,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(syncProvider.notifier).signOut();
    } catch (error) {
      // Logged with its stack by the sync controller.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}
