import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// Lock screen (05): asks once on open; the button asks again. The router leaves once unlocked.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _failed = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _unlock());
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? problem = _failed ? l10n.lockFailed : null;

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
          AppButton(label: l10n.lockUnlock, icon: AppIcons.unlockFor(context), onPressed: _asking ? null : _unlock),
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

}
