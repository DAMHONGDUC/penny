import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_notify_badge.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// Home row (02): a ring of today's spending against the daily budget, or a link to set one.
class BudgetHomeRow extends ConsumerWidget {
  const BudgetHomeRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TodayBudget? today = ref.watch(todayBudgetProvider);

    return _RowCard(
      onTap: () => context.push(AppRoutes.budget),
      children: today == null
          ? <Widget>[
              AppIcon(AppIcons.budget, color: palette.primary),
              SizedBox(width: AppSpacing.w12),
              Expanded(child: Text(l10n.budgetHomeSet, style: AppTypography.bodyStrong(palette))),
            ]
          : <Widget>[
              AppNotifyBadge(
                on: ref.watch(budgetSettingsProvider).value?.notify ?? true,
                child: _Ring(fraction: today.fraction, color: today.isOver ? palette.danger : palette.primary),
              ),
              SizedBox(width: AppSpacing.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(l10n.budgetHomeToday, style: AppTypography.bodyStrong(palette)),
                    // The amounts on their own line, whole: a long pair shrinks to fit rather than being cut off.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text.rich(
                        TextSpan(
                          text: MoneyUtils.format(today.spent),
                          style: AppTypography.amount(palette).copyWith(color: today.isOver ? palette.danger : palette.ink),
                          children: <InlineSpan>[
                            TextSpan(text: ' / ${MoneyUtils.format(today.limit)}', style: AppTypography.body(palette).copyWith(color: palette.muted, fontFeatures: AppTypography.tabular)),
                          ],
                        ),
                        maxLines: 1,
                      ),
                    ),
                    SizedBox(height: AppSpacing.h2),
                    Row(
                      children: <Widget>[
                        // Over budget says so in words and with an icon, not only in red.
                        if (today.isOver) ...<Widget>[AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger), SizedBox(width: AppSpacing.w4)],
                        Flexible(
                          child: Text(
                            today.isOver
                                ? l10n.budgetHomeOver('${MoneyUtils.format(today.spent - today.limit)} ${l10n.currencySuffix}')
                                : l10n.budgetHomeLeft('${MoneyUtils.format(today.limit - today.spent)} ${l10n.currencySuffix}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(palette).copyWith(color: today.isOver ? palette.danger : palette.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
    );
  }
}

/// Surface row, 20 radius, at least 56 tall, ending in a chevron.
class _RowCard extends StatelessWidget {
  const _RowCard({required this.children, required this.onTap});

  final List<Widget> children;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return AppCard(
      radius: AppSpacing.r20,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.h56),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
          child: Row(children: <Widget>[...children, SizedBox(width: AppSpacing.w8), AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted)]),
        ),
      ),
    );
  }
}

/// Today's share of the budget as a ring; the faint full circle is the budget.
class _Ring extends StatelessWidget {
  const _Ring({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: fraction),
          duration: AppMotion.of(context, AppMotion.slow),
          curve: AppMotion.enter,
          builder: (BuildContext _, double value, Widget? _) {
            return SizedBox.square(
              dimension: AppSpacing.budgetRing,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: AppSpacing.w4,
                strokeCap: StrokeCap.round,
                color: color,
                backgroundColor: color.withValues(alpha: _trackAlpha),
              ),
            );
          },
        );
      }

  static const double _trackAlpha = 0.18;
}
