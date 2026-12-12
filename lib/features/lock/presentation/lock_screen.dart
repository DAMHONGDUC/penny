import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_gateway.dart';
import '../../account/presentation/account_sign_in_sheet.dart';
import '../domain/server_unlock.dart';
import '../providers.dart';

/// Lock screen (05): asks once on open; the button asks again. The router leaves once unlocked.
/// In cloud mode with a lost device key it asks for Apple / Google sign-in instead of Face ID.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _failed = false;
  bool _asking = false;
  bool _wrongAccount = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _unlock());
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool needsSignIn = ref.watch(lockProvider.select((LockState lock) => lock.needsSignIn));
    final String? problem = needsSignIn ? (_wrongAccount ? l10n.lockWrongAccount : l10n.lockKeyLost) : (_failed ? l10n.lockFailed : null);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(),
              AppIcon(AppIcons.lock, size: AppIconSize.large, color: palette.primary),
              SizedBox(height: AppSpacing.h16),
              Text(l10n.lockTitle, textAlign: TextAlign.center, style: AppTypography.display(palette)),
              SizedBox(height: AppSpacing.h16),
              AnimatedOpacity(
                opacity: problem == null ? 0 : 1,
                duration: AppMotion.of(context, AppMotion.fast),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger),
                    SizedBox(width: AppSpacing.w4),
                    Flexible(
                      child: Text(problem ?? l10n.lockFailed, textAlign: TextAlign.center, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          needsSignIn
              ? AppButton(label: l10n.lockSignInAgain, onPressed: _asking ? null : _signInAgain)
              : AppButton(label: l10n.lockUnlock, icon: AppIcons.faceId, onPressed: _asking ? null : _unlock),
        ],
      ),
    );
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final String reason = AppLocalizations.of(context).lockReason;

    setState(() => _asking = true);
    final bool confirmed = await ref.read(lockProvider.notifier).unlock(reason);

    if (!confirmed) await AppMotion.failure();
    if (!mounted) return;
    setState(() {
      _asking = false;
      _failed = !confirmed;
    });
  }

  Future<void> _signInAgain() async {
    final String reason = AppLocalizations.of(context).lockReason;
    final AccountProvider? provider = await const AppSheet(child: AccountSignInSheet()).show<AccountProvider>(context);

    if (provider == null || !mounted) return;
    setState(() => _asking = true);
    final CloudUnlockOutcome outcome = await ref.read(lockProvider.notifier).signInAgain(provider, reason);

    if (!outcome.opened) await AppMotion.failure();
    if (!mounted) return;
    setState(() {
      _asking = false;
      _wrongAccount = outcome == CloudUnlockOutcome.wrongAccount;
      _failed = !outcome.opened && outcome != CloudUnlockOutcome.cancelled;
    });
  }
}
