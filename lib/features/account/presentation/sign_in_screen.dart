import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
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

/// Sign in with Apple or Google, opened from Settings: what an account adds, then the two buttons. Optional, never a gate.
/// Signs in and runs the first sync, then goes back; a sign-in that failed or was cancelled stays here.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  /// Both logos fill the same square, so they come out the same height.
  static const String appleLogo = 'assets/auth/apple.svg';
  static const String googleLogo = 'assets/auth/google.svg';

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  /// The button at work; both wait until it is done.
  AccountProvider? _running;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    // Kept alive here: the sync has to follow the new account while this screen waits for it.
    ref.watch(syncProvider);

    return Scaffold(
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
              AppButton(
                label: _running == AccountProvider.apple ? l10n.signInRunning : l10n.storageSignInApple,
                logo: SignInScreen.appleLogo,
                onPressed: _running == null ? () => _signIn(AccountProvider.apple) : null,
              ),
            ],
            actions: <Widget>[
              AppButton(
                label: _running == AccountProvider.google ? l10n.signInRunning : l10n.storageSignInGoogle,
                logo: SignInScreen.googleLogo,
                variant: AppButtonVariant.secondary,
                onPressed: _running == null ? () => _signIn(AccountProvider.google) : null,
              ),
            ],
            footer: l10n.signInOptional,
          ),
        ],
      ),
    );
  }

  Future<void> _signIn(AccountProvider provider) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (ref.read(accountGatewayProvider) == null) {
      AppLogger.special(LogFlow.account, 'session/signInUnavailable', 'sign-in tapped, but this build has no Firebase config file');
      AppNotice(message: l10n.accountSoon, kind: AppNoticeKind.error).show(context);

      return;
    }
    setState(() => _running = provider);
    SyncOutcome outcome;

    try {
      outcome = await ref.read(syncProvider.notifier).signIn(provider, l10n.lockReason);
    } catch (error) {
      // Logged with its stack by the sync controller, whose clean-up failed too.
      outcome = SyncOutcome.failed;
    }

    if (!mounted) return;
    setState(() => _running = null);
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
