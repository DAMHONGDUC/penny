import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/notifications/providers.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_button.dart';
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

/// Daily budget (PLAN.md §2.4): the amount, alerts, privacy, and categories left out. Each change saves at once.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final TextEditingController _custom = TextEditingController();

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

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.budgetTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
          children: <Widget>[
            AppSectionHeader(l10n.budgetAmount),
            SizedBox(height: AppSpacing.h8),
            Wrap(
              spacing: AppSpacing.w8,
              runSpacing: AppSpacing.h8,
              children: <Widget>[
                for (final int amount in BudgetMath.quickPicks)
                  AppChoiceChip(
                    label: '${MoneyUtils.format(amount)}${l10n.currencySuffix}',
                    selected: settings.dailyAmount == amount,
                    onTap: () => _setAmount(settings, amount),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.h12),
            AppTextField(
              controller: _custom,
              hint: l10n.budgetCustomHint,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
              textInputAction: TextInputAction.done,
              onSubmitted: (String text) {
                final int? amount = MoneyUtils.parse(text);

                if (amount != null && amount > 0) _setAmount(settings, amount);
              },
            ),
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(l10n.budgetAlerts),
            SizedBox(height: AppSpacing.h8),
            AppCard(
              child: Column(
                children: <Widget>[
                  AppRow(
                    label: l10n.budgetAlert80,
                    trailing: AppSwitch(value: settings.alertAt80, semanticLabel: l10n.budgetAlert80, onChanged: (bool v) => _save(settings.copyWith(alertAt80: v))),
                  ),
                  const AppDivider(),
                  AppRow(
                    label: l10n.budgetAlertOver,
                    trailing: AppSwitch(value: settings.alertOver, semanticLabel: l10n.budgetAlertOver, onChanged: (bool v) => _save(settings.copyWith(alertOver: v))),
                  ),
                  const AppDivider(),
                  AppRow(
                    label: l10n.budgetHideAmounts,
                    trailing: AppSwitch(
                      value: settings.hideAmounts,
                      semanticLabel: l10n.budgetHideAmounts,
                      onChanged: (bool v) => _save(settings.copyWith(hideAmounts: v)),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(l10n.budgetExcluded),
            SizedBox(height: AppSpacing.h8),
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
            if (settings.isOn) ...<Widget>[
              SizedBox(height: AppSpacing.h32),
              Center(child: AppButton(label: l10n.budgetOff, variant: AppButtonVariant.danger, onPressed: () => _turnOff(settings))),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _setAmount(BudgetSettings settings, int amount) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool wasOff = !settings.isOn;

    _custom.clear();
    await _save(settings.copyWith(dailyAmount: amount));
    if (!wasOff) return;
    final bool granted = await ref.read(notificationGatewayProvider).requestPermission();

    if (!granted && mounted) AppNotice(message: l10n.budgetPermissionDenied, kind: AppNoticeKind.error).show(context);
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
