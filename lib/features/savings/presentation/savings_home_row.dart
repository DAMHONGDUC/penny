import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/savings_kinds.dart';
import '../domain/savings_goal.dart';
import '../providers.dart';

/// Home card under the daily budget: what [pot] holds this month against its target, or a link to set one;
/// both pots share one row.
class SavingsHomeRow extends ConsumerWidget {
  const SavingsHomeRow({super.key, required this.pot});

  final SavingsPot pot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SavingsGoal goal = ref.watch(savingsGoalProvider);
    final int saved = ref.watch(potTotalProvider(pot));
    final int target = goal.targetOf(pot);
    final bool savings = pot == SavingsPot.savings;
    final bool reached = target > 0 && saved >= target;

    final Color tint = reached ? palette.income : palette.primary;

    // Half the home width, beside the other pot: name, the saved figure, the target under it, then the bar.
    return AppCard(
      radius: AppSpacing.r20,
      onTap: () => context.push(AppRoutes.savingsOf(pot.name)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppIcon(AppIcons.forCategory(savings ? SavingsKinds.savingsKey : SavingsKinds.stockIcon), size: AppIconSize.small, color: tint),
                SizedBox(width: AppSpacing.w8),
                Expanded(
                  child: Text(
                    savings ? l10n.savingsHome : l10n.investHome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong(palette),
                  ),
                ),
                AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
              ],
            ),
            SizedBox(height: AppSpacing.h8),
            // No target yet: the card invites to set one instead of showing an empty bar.
            if (target <= 0)
              Text(
                l10n.homeGoalSetUp,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionStrong(palette).copyWith(color: palette.primary),
              )
            else ...<Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(MoneyUtils.format(saved), style: AppTypography.amount(palette).copyWith(color: reached ? palette.income : palette.ink)),
              ),
              Text(
                '/ ${MoneyUtils.format(target)}${l10n.currencySuffix}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular),
              ),
              SizedBox(height: AppSpacing.h8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.rPill),
                child: LinearProgressIndicator(
                  value: (saved / target).clamp(0, 1).toDouble(),
                  minHeight: AppSpacing.h4,
                  color: tint,
                  backgroundColor: palette.track,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
