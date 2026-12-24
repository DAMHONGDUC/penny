import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_round_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_state.dart';
import '../../sync/presentation/sync_outcome_notice.dart';
import '../../sync/providers.dart';
import '../domain/account_gateway.dart';
import '../providers.dart';

/// Sign in with Apple (iPhone only) or Google, opened from Settings: what an account adds, then the buttons. Optional, never a gate.
/// Signs in and runs the first sync, then goes back; a sign-in that failed or was cancelled stays here.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  /// Signing in, then the first sync: the whole screen waits.
  bool _running = false;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    // Kept alive here: the sync has to follow the new account while this screen waits for it.
    ref.watch(syncProvider);

    return AppLoadingOverlay(
      loading: _running,
      message: l10n.signInRunning,
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: AppHeaderBar(title: l10n.accountSignIn),
        body: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h24),
                children: <Widget>[
                  const Center(child: AppRoundIcon(AppIcons.cloud, size: AppIconSize.hero)),
                  SizedBox(height: AppSpacing.h24),
                  Text(l10n.storageSignInTitle, textAlign: TextAlign.center, style: AppTypography.display(palette)),
                  SizedBox(height: AppSpacing.h32),
                  _Point(icon: AppIcons.cloud, title: l10n.signInCloudTitle, body: l10n.signInCloudBody),
                  SizedBox(height: AppSpacing.h20),
                  _Point(icon: AppIcons.phone, title: l10n.signInDevicesTitle, body: l10n.signInDevicesBody),
                  SizedBox(height: AppSpacing.h20),
                  _Point(icon: AppIcons.lock, title: l10n.signInLocalTitle, body: l10n.signInLocalBody),
                ],
              ),
            ),
            AppBottomActions(
              above: <Widget>[
                if (!context.android)
                  AppSocialButton(
                    provider: AppSocialProvider.apple,
                    label: l10n.storageSignInApple,
                    variant: AppButtonVariant.primary,
                    onPressed: () => _signIn(AccountProvider.apple),
                  ),
              ],
              actions: <Widget>[
                AppSocialButton(
                  provider: AppSocialProvider.google,
                  label: l10n.storageSignInGoogle,
                  variant: context.android ? AppButtonVariant.primary : AppButtonVariant.secondary,
                  onPressed: () => _signIn(AccountProvider.google),
                ),
              ],
              footer: l10n.signInOptional,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signIn(AccountProvider provider) async {
    // A second tap can land before the overlay is drawn.
    if (_running) return;
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (ref.read(accountGatewayProvider) == null) {
      AppLogger.special(LogFlow.account, 'session/signInUnavailable', 'sign-in tapped, but this build has no Firebase config file');
      AppNotice(message: l10n.accountSoon, kind: AppNoticeKind.error).show(context);

      return;
    }
    setState(() => _running = true);
    SyncOutcome outcome;

    try {
      outcome = await ref.read(syncProvider.notifier).signIn(provider, l10n.lockReason);
    } catch (error) {
      // Logged with its stack by the sync controller, whose clean-up failed too.
      outcome = SyncOutcome.failed;
    }

    if (!mounted) return;
    setState(() => _running = false);
    SyncOutcomeNotice.show(context, outcome);
    // Signed in even when the first sync did not finish: the account card shows where it stands and tries again.
    if (ref.read(accountGatewayProvider)?.uid != null) context.pop();
  }
}

/// One thing an account adds: a soft icon, a title and a line under it.
class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppRoundIcon(icon),
        SizedBox(width: AppSpacing.w12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: AppTypography.bodyStrong(palette)),
              Text(body, style: AppTypography.caption(palette)),
            ],
          ),
        ),
      ],
    );
  }
}
