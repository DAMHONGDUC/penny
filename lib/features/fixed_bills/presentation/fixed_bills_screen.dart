import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/app_controls.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../domain/saved_qr.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import 'fixed_bill_tile.dart';

/// Recurring expenses and incomes, one kind at a time, most used first: a tap opens the detail.
class FixedBillsScreen extends ConsumerStatefulWidget {
  const FixedBillsScreen({super.key});

  @override
  ConsumerState<FixedBillsScreen> createState() => _FixedBillsScreenState();
}

class _FixedBillsScreenState extends ConsumerState<FixedBillsScreen> {
  CategoryKind _kind = CategoryKind.expense;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<SavedQr>> bills = ref.watch(savedQrsProvider);
    final List<SavedQr> items = (bills.value ?? const <SavedQr>[]).where((SavedQr bill) => bill.kind == _kind).toList();
    final bool income = _kind == CategoryKind.income;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.fixedBillsTitle, large: true),
      body: SafeArea(
        child: AppRefresh(
          screen: 'fixed bills',
          providers: <ProviderOrFamily>[savedQrsProvider],
          child: ListView(
            physics: AppRefresh.physics,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
            children: <Widget>[
              AppSegmented<CategoryKind>(
                segments: <AppSegment<CategoryKind>>[
                  AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
                  AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
                ],
                selected: _kind,
                onChanged: (CategoryKind kind) => setState(() => _kind = kind),
              ),
              SizedBox(height: AppSpacing.h12),
              if (bills.hasValue && items.isEmpty)
                AppEmptyState(icon: income ? AppIcons.fixedBill : AppIcons.qr, title: income ? l10n.fixedIncomeEmpty : l10n.fixedBillsEmpty),
              if (items.isNotEmpty)
                AppCard(
                  child: Column(
                    children: <Widget>[
                      for (final (int index, SavedQr bill) in items.indexed) ...<Widget>[
                        if (index > 0) const AppDivider(),
                        FixedBillTile(bill: bill, onTap: () => context.push('${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${bill.id}')),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(
            label: income ? l10n.fixedIncomeAdd : l10n.fixedBillAdd,
            variant: AppButtonVariant.secondary,
            icon: AppIcons.add,
            onPressed: () => context.push('${AppRoutes.fixedBill}?${AppRoutes.kindParam}=${_kind.name}'),
          ),
        ],
      ),
    );
  }
}
