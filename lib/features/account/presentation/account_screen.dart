import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_round_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_state.dart';
import '../../sync/presentation/sync_outcome_notice.dart';
import '../../sync/presentation/sync_status_text.dart';
import '../../sync/providers.dart';
import '../domain/account_gateway.dart';
import '../providers.dart';

/// The signed-in account, opened from Settings: who it is and where its sync stands; sync now, sign out, delete it.
/// Closes itself once the account is gone.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AccountGateway? account = ref.watch(accountGatewayProvider);
    final SyncState sync = ref.watch(syncProvider);
    final bool running = sync.status == SyncStatus.running;
    final String? email = account?.email;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(
        title: l10n.settingsAccount,
        actions: <Widget>[
          AppRoundButton(
            icon: AppIcons.delete,
            label: l10n.settingsDeleteAccount,
            iconColor: palette.danger,
            onTap: () {
              if (!running) _delete(context, ref);
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h24),
              children: <Widget>[
                const Center(child: AppRoundIcon(AppIcons.account, size: AppIconSize.hero)),
                SizedBox(height: AppSpacing.h16),
                Text(l10n.accountSignedIn, textAlign: TextAlign.center, style: AppTypography.title(palette)),
                if (email != null) Text(email, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
                SizedBox(height: AppSpacing.sectionGap),
                AppSectionHeader(l10n.accountTitle),
                SizedBox(height: AppSpacing.h8),
                AppCard(
                  child: AppRow(
                    leading: AppIcon(AppIcons.cloud, color: sync.status == SyncStatus.failed ? palette.danger : palette.primary),
                    label: SyncStatusText.of(sync, l10n, android: context.android),
                    subtitle: l10n.syncAuto,
                    emphasized: true,
                    trailing: running ? const AppLoading() : null,
                  ),
                ),
              ],
            ),
          ),
          AppBottomActions(
            actions: <Widget>[
              AppButton(label: l10n.accountSignOut, variant: AppButtonVariant.secondary, onPressed: running ? null : () => _signOut(context, ref)),
              AppButton(label: l10n.syncNow, onPressed: running ? null : () => _syncNow(context, ref)),
            ],
          ),
        ],
      ),
    );
  }

  static void _closeIfGone(BuildContext context, WidgetRef ref) {
    if (ref.read(accountGatewayProvider)?.uid == null) context.pop();
  }

  static Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SyncOutcome outcome = await ref.read(syncProvider.notifier).syncNow(l10n.lockReason);

    if (!context.mounted) return;
    SyncOutcomeNotice.show(context, outcome);
    // A device key that is gone signs the account out.
    _closeIfGone(context, ref);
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
    if (context.mounted) _closeIfGone(context, ref);
  }

  /// Asks first, unlike other detail screens: the cloud copy goes for good.
  static Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(
      title: l10n.deleteAccountTitle,
      body: l10n.deleteAccountBody,
      confirmLabel: l10n.deleteAccountConfirm,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !context.mounted) return;
    try {
      final bool deleted = await ref.read(syncProvider.notifier).deleteAccount();

      if (deleted && context.mounted) AppNotice(message: l10n.deleteAccountDone).show(context);
    } on AccountMismatch {
      // Logged by the gateway.
      if (context.mounted) AppNotice(message: l10n.deleteAccountWrong, kind: AppNoticeKind.error).show(context);
    } catch (error) {
      // Logged with its stack by the gateway.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
    if (context.mounted) _closeIfGone(context, ref);
  }
}
