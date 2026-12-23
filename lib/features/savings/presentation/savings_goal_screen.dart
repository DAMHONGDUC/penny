import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../wallets/domain/wallet_group.dart';
import '../../wallets/providers.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_floating_button.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_wheel_picker_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/presentation/widgets/transaction_cards.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import '../../transactions/providers.dart';
import '../../categories/domain/savings_kinds.dart';
import '../domain/savings_goal.dart';
import 'savings_add_sheet.dart';
import '../providers.dart';

/// One pot, savings or investing: the monthly target in the shared amount card, the month against it, then the reminder.
/// The floating plus opens [SavingsAddSheet] to record more into it.
class SavingsGoalScreen extends ConsumerStatefulWidget {
  const SavingsGoalScreen({super.key, this.pot = SavingsPot.savings});

  final SavingsPot pot;

  static const Duration typingPause = Duration(milliseconds: 700);

  @override
  ConsumerState<SavingsGoalScreen> createState() => _SavingsGoalScreenState();
}

class _SavingsGoalScreenState extends ConsumerState<SavingsGoalScreen> {
  Timer? _pause;
  String? _walletId;
  bool _adding = false;

  SavingsPot get _pot => widget.pot;
  bool get _savings => _pot == SavingsPot.savings;

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SavingsGoal goal = ref.watch(savingsGoalProvider);
    final List<TransactionRecord> records = ref.watch(potRecordsProvider(_pot));
    final int month = DateTime.now().month;
    final bool typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final Category? category = _category();
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final String? walletId = wallets.any((Wallet w) => w.id == _walletId)
        ? _walletId
        : switch (WalletGroup.pickDefault(WalletGroup.offered(wallets), ref.watch(lastWalletProvider), orElse: ref.watch(defaultWalletProvider))) { '' => wallets.firstOrNull?.id, final String id => id };

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: _savings ? l10n.savingsHome : l10n.investHome),
      body: AppFloatingAdd(
        label: _savings ? l10n.savingsAddAction : l10n.investAddAction,
        // The category is always this pot's own, so the plus is there only while the user keeps it, and never over the keyboard.
        onAdd: category == null || walletId == null || typing ? null : () => _openAdd(category, wallets, walletId),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppFloatingButton.clearance(context, overBar: false)),
            children: <Widget>[
              // The target is the amount of this screen: first, in the same card every amount is typed in.
              // A target is not money in or out, so it has no sign.
              TransactionAmountCard(
                title: l10n.savingsTargetLabel,
                amount: goal.targetOf(_pot),
                amountKind: AmountKind.plain,
                onChanged: _typedTarget,
              ),
              SizedBox(height: AppSpacing.h16),
              // The month against the target, then its entries under a divider.
              _TitledCard(
                title: _savings ? l10n.savingsGoalCard(month) : l10n.investGoalCard(month),
                children: <Widget>[
                  _Progress(target: goal.targetOf(_pot), saved: ref.watch(potTotalProvider(_pot))),
                  const AppDivider(),
                  if (records.isEmpty)
                    AppEmptyState(kind: AppEmptyKind.inline, title: _savings ? l10n.savingsNone : l10n.investNone)
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20, vertical: AppSpacing.h4),
                      child: Column(
                        children: <Widget>[
                          for (final TransactionRecord r in records)
                            TransactionTile(record: r, onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${r.id}')),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.h16),
              _TitledCard(
                title: l10n.savingsRemindTitle,
                children: <Widget>[
                  AppRow(
                    label: l10n.savingsRemind,
                    subtitle: l10n.savingsRemindBody(SavingsGoal.remindDays),
                    emphasized: true,
                    trailing: AppSwitch(value: goal.remindOn, semanticLabel: l10n.savingsRemind, onChanged: (bool on) => _setRemind(goal, on)),
                  ),
                  const AppDivider(),
                  AppDimmed(
                    enabled: goal.remindOn,
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.savingsRemindAt,
                          // The time is picked in a sheet, like every reminder time.
                          onTap: () => _pickRemindTime(goal),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(_format(goal.remindMinutes), style: AppTypography.bodyStrong(palette).copyWith(fontFeatures: AppTypography.tabular)),
                              SizedBox(width: AppSpacing.w4),
                              AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickRemindTime(SavingsGoal goal) async {
    final TimeOfDay? picked = await AppWheelPickerSheet.time(
      context,
      title: AppLocalizations.of(context).savingsRemindAt,
      initial: TimeOfDay(hour: goal.remindMinutes ~/ 60, minute: goal.remindMinutes % 60),
    );

    if (picked == null) return;
    await ref.read(savingsGoalProvider.notifier).save(goal.copyWith(remindMinutes: picked.hour * 60 + picked.minute));
  }

  static String _format(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  /// This month's category for the pot: the default one first, else one with its icon.
  Category? _category() {
    final List<Category> month = ref.watch(monthCategoriesProvider((MonthUtils.currentKey(), CategoryKind.expense))).value ?? const <Category>[];
    final Iterable<Category> mine = month.where((Category c) => !c.hidden && SavingsPot.ofCategory(c.id, c.iconKey) == _pot);
    final String defaultId = _savings ? SavingsKinds.savingsKey : SavingsKinds.investKey;

    return mine.where((Category c) => c.id == defaultId).firstOrNull ?? mine.firstOrNull;
  }

  /// Saves a moment after the last digit: the number keyboard has no Return key to submit with. An emptied field
  /// clears the target.
  void _typedTarget(int target) {
    _pause?.cancel();
    _pause = Timer(SavingsGoalScreen.typingPause, () async {
      final SavingsGoal goal = ref.read(savingsGoalProvider);

      if (target == goal.targetOf(_pot)) return;
      final SavingsGoal next = goal.withTarget(_pot, target);

      await ref.read(savingsGoalProvider.notifier).save(next);
      if (!goal.isSet && next.isSet && goal.remindOn && mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
    });
  }

  Future<void> _setRemind(SavingsGoal goal, bool on) async {
    await ref.read(savingsGoalProvider.notifier).save(goal.copyWith(remindOn: on));
    if (on && mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
  }

  Future<void> _openAdd(Category category, List<Wallet> wallets, String walletId) async {
    // The entry before is still being saved.
    if (_adding) return;
    final SavingsEntry? entry = await SavingsAddSheet.show(context, savings: _savings, wallets: wallets, walletId: walletId);

    if (entry == null || !mounted) return;
    setState(() => _walletId = entry.walletId);
    await _add(category, entry.walletId, entry.amount);
  }

  Future<void> _add(Category category, String walletId, int amount) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Category> categories = ref.read(monthCategoriesProvider((MonthUtils.currentKey(), CategoryKind.expense))).value ?? <Category>[category];

    _adding = true;
    try {
      await ref
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              kind: CategoryKind.expense,
              amount: amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              categoryTone: category.tone,
              walletId: walletId,
              note: '',
              occurredAt: DateTime.now(),
            ),
            categories: categories,
            l10n: l10n,
          );
      await AppMotion.success();
      if (mounted) AppNotice(message: l10n.savingsAdded, kind: AppNoticeKind.success).show(context);
    } catch (error) {
      // Logged with its stack by the repository.
      await AppMotion.failure();
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      _adding = false;
    }
  }
}

/// A card with its title above it, outside the card; its rows stretch across it.
class _TitledCard extends StatelessWidget {
  const _TitledCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCardSection(
      title: title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// Put aside this month against the target: the figure, a bar, and what is left or how far past it.
class _Progress extends StatelessWidget {
  const _Progress({required this.target, required this.saved});

  final int target;
  final int saved;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isSet = target > 0;
    final double fraction = isSet ? (saved / target).clamp(0, 1).toDouble() : 0;
    final bool reached = isSet && saved >= target;
    final String money = l10n.currencySuffix;
    final String status = !isSet
        ? l10n.savingsNoTarget
        : reached
        ? (saved > target ? l10n.savingsOver('${MoneyUtils.format(saved - target)} $money') : l10n.savingsReached)
        : l10n.savingsLeft('${MoneyUtils.format(target - saved)} $money');

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.w20, AppSpacing.h16, AppSpacing.w20, AppSpacing.h8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Shrinks rather than cuts the target off when the figures are long.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: MoneyUtils.format(saved),
                style: AppTypography.display(palette).copyWith(color: reached ? palette.income : palette.ink, fontFeatures: AppTypography.tabular),
                children: <InlineSpan>[
                  if (isSet)
                    TextSpan(
                      text: ' / ${MoneyUtils.format(target)}',
                      style: AppTypography.title(palette).copyWith(color: palette.muted),
                    ),
                ],
              ),
              maxLines: 1,
            ),
          ),
          SizedBox(height: AppSpacing.h12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.rPill),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: AppSpacing.h4 * 1.5,
              color: reached ? palette.income : palette.primary,
              backgroundColor: palette.track,
            ),
          ),
          SizedBox(height: AppSpacing.h8),
          Row(
            children: <Widget>[
              if (reached) ...<Widget>[AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.income), SizedBox(width: AppSpacing.w4)],
              Flexible(
                child: Text(status, style: AppTypography.caption(palette).copyWith(color: reached ? palette.income : palette.muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
