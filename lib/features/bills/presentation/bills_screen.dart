import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_refresh.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/domain/transaction_list_filter.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../../../core/widgets/app_header.dart';
import 'bill_image.dart';

/// Bills on their own page, from Settings; the same grid as the Transactions tab.
class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.billsTitle, large: true),
      body: SafeArea(
        child: AppRefresh(
          screen: 'bills',
          providers: <ProviderOrFamily>[billTransactionsProvider],
          child: CustomScrollView(
            physics: AppRefresh.physics,
            slivers: <Widget>[SliverPadding(padding: EdgeInsets.all(AppSpacing.gutter), sliver: const BillsGrid())],
          ),
        ),
      ),
    );
  }
}

/// Bills (15): the selected month's transactions that carry a photo, two to a row, newest first.
class BillsGrid extends ConsumerWidget {
  const BillsGrid({super.key, this.filter = const TransactionListFilter()});

  /// The Transactions tab's filter; the Settings page shows every bill.
  final TransactionListFilter filter;

  static const int columns = 2;

  /// Card height over its width: photo on top, two lines of text under it.
  static const double cardAspect = 0.78;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final AsyncValue<List<TransactionRecord>> bills = ref.watch(billTransactionsProvider);
    final List<TransactionRecord> items =
        filter.apply((bills.value ?? const <TransactionRecord>[]).where((TransactionRecord r) => MonthUtils.keyOf(r.occurredAt) == monthKey).toList());

    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.h12),
            child: Text(
              l10n.txMonthBills(l10n.homeMonth(MonthUtils.startOf(monthKey).month).toUpperCase(), items.length),
              style: AppTypography.overline(palette),
            ),
          ),
        ),
        if (bills.hasValue && items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.h48),
              child: Column(
                children: <Widget>[
                  AppIcon(AppIcons.receipt, size: AppIconSize.large, color: palette.primary),
                  SizedBox(height: AppSpacing.h12),
                  Text(l10n.billsEmpty, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
                ],
              ),
            ),
          ),
        SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.h12,
            crossAxisSpacing: AppSpacing.w12,
            childAspectRatio: cardAspect,
          ),
          itemCount: items.length,
          itemBuilder: (BuildContext context, int index) => _BillCard(record: items[index]),
        ),
      ],
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.record});

  static final DateFormat _date = DateFormat('dd/MM');

  final TransactionRecord record;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = record.note.isEmpty ? record.categoryName : record.note;
    final String amount = MoneyUtils.signed(record.amount, isIncome: record.isIncome);

    return Semantics(
      button: true,
      label: '$title $amount${l10n.currencySuffix} ${_date.format(record.occurredAt)}',
      excludeSemantics: true,
      child: AppCard(
        radius: AppSpacing.r20,
        onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${record.id}'),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.w8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.r12),
                  child: SizedBox(width: double.infinity, child: BillImage(path: record.billThumbPath ?? record.billPhotoPath!)),
                ),
              ),
              SizedBox(height: AppSpacing.h8),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(palette)),
                    Text.rich(
                      TextSpan(
                        text: amount,
                        style: AppTypography.captionStrong(palette).copyWith(color: palette.amountColor(income: record.isIncome, fixedBill: record.isFixedBill), fontFeatures: AppTypography.tabular),
                        children: <InlineSpan>[TextSpan(text: ' · ${_date.format(record.occurredAt)}', style: AppTypography.caption(palette))],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
