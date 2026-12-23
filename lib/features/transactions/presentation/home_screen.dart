import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../savings/presentation/savings_home_row.dart';
import '../../savings/domain/savings_goal.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/bootstrap/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../budget/presentation/budget_home_row.dart';
import '../domain/entities/month_summary.dart';
import '../domain/entities/transaction_record.dart';
import '../../notifications/presentation/inbox_bell.dart';
import '../providers.dart';
import 'widgets/balance_card.dart';
import '../../../core/utils/month_utils.dart';
import 'widgets/date_filter_chip.dart';
import 'widgets/date_range_sheet.dart';
import 'widgets/transaction_tile.dart';

/// Overview (02): balance, today's budget, three quick ways in, what waits for confirmation, the latest rows.
/// Spacing: [AppSpacing.sectionGap] between sections, [AppSpacing.h12] between the cards of one section.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Rows under Recent; the Transactions tab has the rest.
  static const int recentCount = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final AsyncValue<List<TransactionRecord>> records = ref.watch(monthTransactionsProvider(monthKey));
    final MonthSummary summary = ref.watch(monthSummaryProvider(monthKey)).value ?? MonthSummary.of(const <TransactionRecord>[]);
    final List<TransactionRecord> recent = (records.value ?? const <TransactionRecord>[]).take(recentCount).toList();
    final int pending = (ref.watch(pendingTransactionsProvider).value ?? const <TransactionRecord>[]).length;

    return SafeArea(
      bottom: false,
      child: AppRefresh(
        screen: 'home',
        providers: <ProviderOrFamily>[monthTransactionsProvider, monthSummaryProvider, pendingTransactionsProvider],
        child: CustomScrollView(
          physics: AppRefresh.physics,
          slivers: <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, 0),
              sliver: SliverList.list(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      // Home's budget is monthly, so its date chip offers whole months only; Reset goes back to this month.
                      DateFilterChip(
                        range: null,
                        monthKey: ref.watch(selectedMonthProvider),
                        modes: const <DateRangeMode>[DateRangeMode.month],
                        onChanged: ((DateTime, DateTime)? range) =>
                            ref.read(selectedMonthProvider.notifier).select(range == null ? MonthUtils.currentKey() : MonthUtils.keyOf(range.$1)),
                      ),
                      const Spacer(),
                      AppRoundButton(icon: AppIcons.qr, label: l10n.scanTitle, onTap: () => context.push(AppRoutes.scan)),
                      SizedBox(width: AppSpacing.w8),
                      // The bell opens the Notifications screen and counts the unread ones.
                      const InboxBell(),
                    ],
                  ),
                  if (ref.watch(demoDataProvider)) ...<Widget>[
                    SizedBox(height: AppSpacing.h4),
                    Row(
                      children: <Widget>[
                        AppIcon(AppIcons.info, size: AppIconSize.small, color: palette.primary),
                        SizedBox(width: AppSpacing.w4),
                        Text(l10n.homeDemoBanner, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                      ],
                    ),
                  ],
                  SizedBox(height: AppSpacing.h16),
                  // What waits for the user's answer comes first on Home.
                  if (pending > 0) ...<Widget>[_PendingBanner(count: pending), SizedBox(height: AppSpacing.h12)],
                  // The month at a glance: balance, then today's budget under it.
                  // The month's balance opens its transactions; the tab shows the same month.
                  BalanceCard(summary: summary, monthKey: monthKey, onTap: () => context.go(AppRoutes.transactions)),
                  SizedBox(height: AppSpacing.h12),
                  const BudgetHomeRow(),
                  SizedBox(height: AppSpacing.h12),
                  // Savings and investing: two cards in one row, each as tall as the taller one.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final (int index, SavingsPot pot) in SavingsPot.values.indexed) ...<Widget>[
                          if (index > 0) SizedBox(width: AppSpacing.w12),
                          Expanded(child: SavingsHomeRow(pot: pot)),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.h12),
                  // Quick access: three in one row; the daily budget already has its row above.
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _QuickAction(icon: AppIcons.fixedBill, label: l10n.homeQuickFixedBills, onTap: () => context.push(AppRoutes.fixedBills)),
                      ),
                      SizedBox(width: AppSpacing.w12),
                      Expanded(
                        child: _QuickAction(icon: AppIcons.categories, label: l10n.categoriesTitle, onTap: () => context.push(AppRoutes.categories)),
                      ),
                      SizedBox(width: AppSpacing.w12),
                      Expanded(
                        child: _QuickAction(icon: AppIcons.add, label: l10n.homeQuickManual, onTap: () => context.push(AppRoutes.add)),
                      ),
                    ],
                  ),
                  // The header is a 44 tap area tall, with or without its button, so this gap plus its slack reads as one section gap.
                  SizedBox(height: AppSpacing.h8),
                  Row(
                    children: <Widget>[
                      SizedBox(height: AppSpacing.touchTarget),
                      Expanded(child: Text(l10n.homeRecentTitle, style: AppTypography.bodyStrong(palette))),
                      if (recent.isNotEmpty)
                        TextButton(
                          onPressed: () => context.go(AppRoutes.transactions),
                          child: Text(l10n.homeSeeAll, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                        ),
                    ],
                  ),
                  for (final TransactionRecord record in recent)
                    TransactionTile(record: record, onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${record.id}')),
                ],
              ),
            ),
            // No rows: the empty state sits in the middle of the space the recent list would fill.
            if (records.hasValue && recent.isEmpty)
              SliverPadding(
                padding: EdgeInsets.only(bottom: AppSpacing.navClearance(context)),
                sliver: AppEmptyFill(
                  empty: AppEmptyState(title: l10n.homeEmptyTitle, body: l10n.homeEmptyBody),
                ),
              )
            else
              SliverToBoxAdapter(child: SizedBox(height: AppSpacing.navClearance(context))),
          ],
        ),
      ),
    );
  }
}

/// One of the three tiles: Fixed bills, Payments, Manual entry. The QR scan is in the top row, the quick note in the bottom bar, the budget in its row.
class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: AppCard(
        radius: AppSpacing.r20,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8, vertical: AppSpacing.h16),
          // Icon over the label: a third of the row is too narrow to put them side by side.
          child: Column(
            children: <Widget>[
              AppIcon(icon),
              SizedBox(height: AppSpacing.h8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionStrong(palette).copyWith(color: palette.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pending count banner: opens the confirmation screen (05).
class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Material(
      color: palette.accentSoft,
      borderRadius: BorderRadius.circular(AppSpacing.r16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.r16),
        onTap: () => context.push(AppRoutes.pending),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSpacing.bannerHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16),
            child: Row(
              children: <Widget>[
                SizedBox.square(
                  dimension: AppSpacing.w8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
                  ),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(child: Text(l10n.homePendingCount(count), style: AppTypography.body(palette))),
                AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
