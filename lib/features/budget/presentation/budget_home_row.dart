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
import '../providers.dart';

/// "Today 120.000 / 300.000" with a bar, or a link to set the budget; opens the budget screen.
class BudgetHomeRow extends ConsumerWidget {
  const BudgetHomeRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TodayBudget? today = ref.watch(todayBudgetProvider);
    final Color barColor = today != null && today.isOver ? palette.danger : palette.primary;

    return AppCard(
      child: InkWell(
        onTap: () => context.push(AppRoutes.budget),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.w16),
          child: today == null
              ? Row(
                  children: <Widget>[
                    AppIcon(AppIcons.budget, color: palette.primary),
                    SizedBox(width: AppSpacing.w12),
                    Expanded(child: Text(l10n.budgetHomeSet, style: AppTypography.bodyStrong(palette))),
                    AppIcon(AppIcons.chevron, color: palette.muted),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (today.isOver) ...<Widget>[AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger), SizedBox(width: AppSpacing.w4)],
                        Expanded(child: Text(l10n.budgetHomeToday, style: AppTypography.caption(palette))),
                        Text(
                          l10n.budgetHomeValue(MoneyUtils.format(today.spent), '${MoneyUtils.format(today.limit)}${l10n.currencySuffix}'),
                          style: AppTypography.amount(palette).copyWith(color: today.isOver ? palette.danger : null),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.h8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.rPill),
                      child: SizedBox(
                        height: AppSpacing.h4,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            ColoredBox(color: palette.track),
                            FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: today.fraction, child: ColoredBox(color: barColor)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
