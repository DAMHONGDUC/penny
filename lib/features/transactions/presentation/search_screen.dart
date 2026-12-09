import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/transaction_record.dart';
import '../domain/transaction_filter.dart';
import '../providers.dart';
import 'widgets/transaction_tile.dart';

/// Find transactions across every month by note or category, narrowed by wallet and category.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _query = TextEditingController();
  String? _walletId;
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    ref.invalidate(allTransactionsProvider);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<TransactionRecord> all = ref.watch(allTransactionsProvider).value ?? const <TransactionRecord>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Map<String, String> categories = <String, String>{for (final TransactionRecord r in all) r.categoryId: r.categoryName};
    final TransactionFilter filter = TransactionFilter(query: _query.text, walletId: _walletId, categoryId: _categoryId);
    final List<TransactionRecord> results = filter.isEmpty ? const <TransactionRecord>[] : filter.apply(all);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.searchTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
              child: Column(
                children: <Widget>[
                  AppTextField(
                    controller: _query,
                    autofocus: true,
                    hint: l10n.searchHint,
                    textInputAction: TextInputAction.search,
                    onChanged: (String _) => setState(() {}),
                  ),
                  SizedBox(height: AppSpacing.h8),
                  Row(
                    children: <Widget>[
                      _FilterMenu(
                        label: wallets.where((Wallet w) => w.id == _walletId).firstOrNull?.name ?? l10n.searchAllWallets,
                        active: _walletId != null,
                        options: <String?, String>{null: l10n.searchAllWallets, for (final Wallet w in wallets) w.id: w.name},
                        onSelected: (String? id) => setState(() => _walletId = id),
                      ),
                      SizedBox(width: AppSpacing.w8),
                      _FilterMenu(
                        label: categories[_categoryId] ?? l10n.searchAllCategories,
                        active: _categoryId != null,
                        options: <String?, String>{null: l10n.searchAllCategories, ...categories},
                        onSelected: (String? id) => setState(() => _categoryId = id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: !filter.isEmpty && results.isEmpty
                  ? Padding(
                      padding: EdgeInsets.only(top: AppSpacing.h48),
                      child: Text(l10n.searchEmpty, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                      itemCount: results.length,
                      separatorBuilder: (BuildContext _, int _) => const AppDivider(),
                      itemBuilder: (BuildContext context, int index) => TransactionTile(
                        record: results[index],
                        onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${results[index].id}'),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({required this.label, required this.active, required this.options, required this.onSelected});

  final String label;
  final bool active;
  final Map<String?, String> options;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return PopupMenuButton<String?>(
      onSelected: onSelected,
      color: palette.surface,
      itemBuilder: (BuildContext _) => <PopupMenuEntry<String?>>[
        for (final MapEntry<String?, String> option in options.entries)
          PopupMenuItem<String?>(value: option.key, child: Text(option.value, style: AppTypography.body(palette))),
      ],
      child: IgnorePointer(
        child: AppChoiceChip(label: label, selected: active, onTap: () {}),
      ),
    );
  }
}
