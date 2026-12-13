import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../domain/budget.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// Daily budget (PLAN.md §2.4): the amount, alerts, privacy, and categories left out. Each change saves at once.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final TextEditingController _custom = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The big field shows the saved limit in ink, not as a grey hint.
    ref.listenManual<AsyncValue<BudgetSettings>>(budgetSettingsProvider, (AsyncValue<BudgetSettings>? _, AsyncValue<BudgetSettings> next) {
      final int? amount = next.value?.dailyAmount;
      final String text = amount == null ? '' : MoneyUtils.format(amount);

      if (_custom.text != text) _custom.text = text;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BudgetSettings settings = ref.watch(budgetSettingsProvider).value ?? const BudgetSettings();
    final List<Category> categories = (ref.watch(monthCategoriesProvider((MonthUtils.currentKey(), CategoryKind.expense))).value ?? const <Category>[])
        .where((Category c) => c.role == CategoryRole.spending)
        .toList();
    final TodayBudget? today = ref.watch(todayBudgetProvider);
    final List<String> excludedNames =
        categories.where((Category c) => settings.excludedCategoryIds.contains(c.id) || !c.inDailyBudget).map((Category c) => c.name).toList();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.budgetTitle, large: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h32),
          children: <Widget>[
            Text(l10n.budgetDailyMax, textAlign: TextAlign.center, style: AppTypography.overline(palette)),
            SizedBox(height: AppSpacing.h8),
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: palette.primary, width: AppSpacing.h2))),
                child: Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.h4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      IntrinsicWidth(
                        child: AppTextField(
                          controller: _custom,
                          plain: true,
                          textAlign: TextAlign.center,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                          textInputAction: TextInputAction.done,
                          style: AppTypography.display(palette),
                          onSubmitted: (String text) {
                            final int? amount = MoneyUtils.parse(text);

                            if (amount != null && amount > 0) _setAmount(settings, amount);
                          },
                        ),
                      ),
                      SizedBox(width: AppSpacing.w4),
                      Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: palette.muted)),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.h16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.w8,
              runSpacing: AppSpacing.h8,
              children: <Widget>[
                for (final int amount in BudgetMath.quickPicks)
                  Semantics(
                    label: '${MoneyUtils.format(amount)}${l10n.currencySuffix}',
                    excludeSemantics: true,
                    child: AppChoiceChip(label: _short(l10n, amount), selected: settings.dailyAmount == amount, onTap: () => _setAmount(settings, amount)),
                  ),
              ],
            ),
            if (today != null) ...<Widget>[SizedBox(height: AppSpacing.h20), _TodayCard(today: today)],
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(l10n.budgetAlerts),
            SizedBox(height: AppSpacing.h8),
            AppCard(
              child: Column(
                children: <Widget>[
                  // One switch for all of the budget's notices; while it is off the options under it fade out and keep their values.
                  AppRow(
                    label: l10n.budgetNotify,
                    emphasized: true,
                    trailing: AppSwitch(value: settings.notify, semanticLabel: l10n.budgetNotify, onChanged: (bool on) => _setNotify(settings, on)),
                  ),
                  const AppDivider(),
                  AppDimmed(
                    enabled: settings.notify,
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.budgetAlert80,
                          emphasized: true,
                          trailing: AppSwitch(value: settings.alertAt80, semanticLabel: l10n.budgetAlert80, onChanged: (bool v) => _save(settings.copyWith(alertAt80: v))),
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.budgetAlertOver,
                          emphasized: true,
                          trailing: AppSwitch(value: settings.alertOver, semanticLabel: l10n.budgetAlertOver, onChanged: (bool v) => _save(settings.copyWith(alertOver: v))),
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.budgetHideAmounts,
                          emphasized: true,
                          trailing: AppSwitch(
                            value: settings.hideAmounts,
                            semanticLabel: l10n.budgetHideAmounts,
                            onChanged: (bool v) => _save(settings.copyWith(hideAmounts: v)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const AppDivider(),
                  AppRow(
                    label: l10n.budgetExcludedRow,
                    emphasized: true,
                    onTap: () => _pickExcluded(categories),
                    trailing: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              excludedNames.isEmpty ? l10n.budgetExcludedNone : excludedNames.join(', '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(palette).copyWith(color: palette.muted),
                            ),
                          ),
                          AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (settings.isOn) ...<Widget>[
              SizedBox(height: AppSpacing.h24),
              Center(
                child: TextButton(
                  onPressed: () => _turnOff(settings),
                  child: Text(l10n.budgetOff, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// "300k", "1 tr": the chips stay on one line.
  String _short(AppLocalizations l10n, int amount) =>
      amount >= _million ? l10n.budgetChipMillion(amount ~/ _million) : l10n.budgetChipThousand(amount ~/ _thousand);

  static const int _thousand = 1000;
  static const int _million = 1000000;

  /// Categories left out, as chips in a sheet; each tap saves.
  Future<void> _pickExcluded(List<Category> categories) => AppSheet(
        child: Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? _) {
            final AppPalette palette = context.palette;
            final AppLocalizations l10n = AppLocalizations.of(context);
            final BudgetSettings settings = ref.watch(budgetSettingsProvider).value ?? const BudgetSettings();

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.budgetExcluded, style: AppTypography.overline(palette)),
                SizedBox(height: AppSpacing.h12),
                Wrap(
                  spacing: AppSpacing.w8,
                  runSpacing: AppSpacing.h8,
                  children: <Widget>[
                    for (final Category category in categories)
                      AppChoiceChip(
                        label: category.name,
                        selected: settings.excludedCategoryIds.contains(category.id) || !category.inDailyBudget,
                        onTap: () => _toggleExcluded(settings, category.id),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ).show<void>(context);

  Future<void> _setAmount(BudgetSettings settings, int amount) async {
    final bool wasOff = !settings.isOn;

    FocusManager.instance.primaryFocus?.unfocus();
    _custom.text = MoneyUtils.format(amount);
    await _save(settings.copyWith(dailyAmount: amount));
    if (wasOff && settings.notify && mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
  }

  /// The master switch; turning it on asks for permission. The options under it keep their values either way.
  Future<void> _setNotify(BudgetSettings settings, bool on) async {
    await _save(settings.copyWith(notify: on));
    if (on && mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
  }

  Future<void> _toggleExcluded(BudgetSettings settings, String id) {
    final Set<String> excluded = <String>{...settings.excludedCategoryIds};

    if (!excluded.remove(id)) excluded.add(id);

    return _save(settings.copyWith(excludedCategoryIds: excluded));
  }

  Future<void> _turnOff(BudgetSettings settings) async {
    await _save(
      BudgetSettings(
        excludedCategoryIds: settings.excludedCategoryIds,
        notify: settings.notify,
        alertAt80: settings.alertAt80,
        alertOver: settings.alertOver,
        hideAmounts: settings.hideAmounts,
      ),
    );
    if (mounted) context.pop();
  }

  Future<void> _save(BudgetSettings settings) async {
    try {
      await ref.read(budgetRepositoryProvider).save(settings);
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// Today against the budget (12): spent / limit, a bar, and what is left or over in words.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.today});

  final TodayBudget today;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color bar = today.isOver ? palette.danger : palette.primary;
    final String gap = '${MoneyUtils.format((today.limit - today.spent).abs())} ${l10n.currencySuffix}';

    return AppCard(
      radius: AppSpacing.r20,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(l10n.budgetHomeToday, style: AppTypography.bodyStrong(palette))),
                Text.rich(
                  TextSpan(
                    text: MoneyUtils.format(today.spent),
                    style: AppTypography.amount(palette).copyWith(color: today.isOver ? palette.danger : palette.ink),
                    children: <InlineSpan>[TextSpan(text: ' / ${MoneyUtils.format(today.limit)}', style: AppTypography.body(palette).copyWith(color: palette.muted))],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.h8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.rPill),
              child: SizedBox(
                height: AppSpacing.h8,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ColoredBox(color: palette.track),
                    FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: today.fraction, child: ColoredBox(color: bar)),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.h8),
            Row(
              children: <Widget>[
                if (today.isOver) ...<Widget>[AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger), SizedBox(width: AppSpacing.w4)],
                Text(
                  today.isOver ? l10n.budgetOverToday(gap) : l10n.budgetLeftToday(gap),
                  style: AppTypography.caption(palette).copyWith(color: today.isOver ? palette.danger : palette.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
