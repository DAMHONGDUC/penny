import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_round_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_state.dart';
import '../../sync/presentation/sync_status_text.dart';
import '../../sync/providers.dart';
import '../providers.dart';

/// The account in Settings, with no card of its own. Signed out: what an account adds and the way to sign in.
/// Signed in: one row with where the sync stands, turning while one runs, that opens the account's screen.
class AccountPanel extends ConsumerWidget {
  const AccountPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (ref.watch(accountUidProvider).value != null) {
      final SyncState sync = ref.watch(syncProvider);

      return AppRow(
        leading: const AppRoundIcon(AppIcons.account),
        label: l10n.accountSignedIn,
        subtitle: SyncStatusText.of(sync, l10n, android: context.android),
        emphasized: true,
        trailing: sync.status == SyncStatus.running ? const AppLoading() : AppIcon(AppIcons.chevron, color: palette.muted),
        onTap: () => context.push(AppRoutes.account),
      );
    }

    return Padding(
      padding: EdgeInsets.all(AppSpacing.w16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const AppRoundIcon(AppIcons.account),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.accountTitle, style: AppTypography.bodyStrong(palette)),
                    Text(l10n.accountSignedOutBody, style: AppTypography.caption(palette)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.h12),
          AppButton(label: l10n.accountSignIn, onPressed: () => context.push(AppRoutes.signIn)),
        ],
      ),
    );
  }
}
