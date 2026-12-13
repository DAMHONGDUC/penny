import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_refresh.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/saved_qr.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import 'fixed_bill_tile.dart';

/// Fixed bills, most used first: tap to pay, the pencil to edit.
class FixedBillsScreen extends ConsumerWidget {
  const FixedBillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<SavedQr>> bills = ref.watch(savedQrsProvider);
    final List<SavedQr> items = bills.value ?? const <SavedQr>[];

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
              if (bills.hasValue && items.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.h32),
                  child: Column(
                    children: <Widget>[
                      AppIcon(AppIcons.qr, size: AppIconSize.large, color: palette.primary),
                      SizedBox(height: AppSpacing.h12),
                      Text(l10n.fixedBillsEmpty, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
                    ],
                  ),
                ),
              if (items.isNotEmpty)
                AppCard(
                  child: Column(
                    children: <Widget>[
                      for (final (int index, SavedQr bill) in items.indexed) ...<Widget>[
                        if (index > 0) AppDivider(inset: AppSpacing.dividerBadgeInset),
                        FixedBillTile(
                          bill: bill,
                          onTap: () => context.push('${AppRoutes.qrConfirm}?${AppRoutes.idParam}=${bill.id}'),
                          trailing: IconButton(
                            tooltip: l10n.commonEdit,
                            onPressed: () => context.push('${AppRoutes.fixedBill}?${AppRoutes.idParam}=${bill.id}'),
                            icon: AppIcon(AppIcons.edit, color: palette.muted),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[AppButton(label: l10n.fixedBillAdd, variant: AppButtonVariant.secondary, icon: AppIcons.add, onPressed: () => context.push(AppRoutes.fixedBill))],
      ),
    );
  }
}
