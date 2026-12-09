import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import 'bill_image.dart';

/// Every transaction with a bill photo, newest first, as a grid of thumbnails.
class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  static const int columns = 3;
  static final DateFormat _date = DateFormat('dd/MM');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<TransactionRecord>> bills = ref.watch(billTransactionsProvider);
    final List<TransactionRecord> items = bills.value ?? const <TransactionRecord>[];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.billsTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: bills.hasValue && items.isEmpty
            ? Padding(
                padding: EdgeInsets.all(AppSpacing.h48),
                child: Column(
                  children: <Widget>[
                    AppIcon(AppIcons.receipt, size: AppIconSize.large, color: palette.primary),
                    SizedBox(height: AppSpacing.h12),
                    Text(l10n.billsEmpty, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
                  ],
                ),
              )
            : GridView.builder(
                padding: EdgeInsets.all(AppSpacing.gutter),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, mainAxisSpacing: AppSpacing.h8, crossAxisSpacing: AppSpacing.w8),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final TransactionRecord record = items[index];

                  return Semantics(
                    button: true,
                    label: '${record.categoryName} ${MoneyUtils.format(record.amount)}${l10n.currencySuffix} ${_date.format(record.occurredAt)}',
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${record.id}'),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.r12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            BillImage(path: record.billThumbPath ?? record.billPhotoPath!),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: ColoredBox(
                                color: palette.surface,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4, vertical: AppSpacing.h2),
                                  child: Text(_date.format(record.occurredAt), style: AppTypography.caption(palette)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
