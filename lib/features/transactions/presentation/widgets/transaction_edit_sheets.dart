import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_bottom_actions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_wheel_picker_sheet.dart';
import 'transaction_filter_sheet.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_switch_views.dart';
import '../../../../core/widgets/app_tag_pill.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../../categories/presentation/category_grid.dart';
import '../../../categories/providers.dart';
import '../../domain/entities/transaction_record.dart';
import '../../../wallets/domain/wallet_group.dart';
import '../../../wallets/providers.dart';

/// One sheet per editable field of a transaction; each returns the new value, or null when cancelled.
abstract final class TransactionEditSheets {
  /// The month's categories of one kind; the sheet's own switch moves to the other kind, and the pick carries its kind.
  static Future<Category?> categoryFor(BuildContext context, {required CategoryKind kind, required DateTime at, String? selectedId}) => AppSheet(
    child: _CategoryEditor(kind: kind, at: at, selectedId: selectedId),
  ).show<Category>(context);

  /// Its button adds a source (a card on the credit tab): the new one is returned as picked.
  static Future<String?> wallet(BuildContext context, List<Wallet> wallets, String current) async {
    final String? picked = await AppSheet(
      child: _WalletEditor(wallets: wallets, current: current),
    ).show<String>(context);

    final bool adds = picked == _WalletEditor.addNew || picked == _WalletEditor.addNewCard;

    if (!adds || !context.mounted) return adds ? null : picked;

    return switch (picked) {
      _WalletEditor.addNew => context.push<String>(AppRoutes.addWallet),
      _WalletEditor.addNewCard => context.push<String>('${AppRoutes.addWallet}?${AppRoutes.kindParam}=${WalletKind.credit.name}'),
      _ => picked,
    };
  }

  /// A transaction's day on the shared date wheels, up to today; the time of day is kept.
  static Future<DateTime?> day(BuildContext context, DateTime at) async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime? day = await AppWheelPickerSheet.date(
      context,
      title: AppLocalizations.of(context).addDate,
      initial: at,
      first: DateTime(today.year - TransactionFilterSheet.yearsBack),
      last: today,
    );

    return day == null ? null : DateTime(day.year, day.month, day.day, at.hour, at.minute);
  }

  /// A transaction's time on the shared time wheels; the day is kept.
  static Future<DateTime?> time(BuildContext context, DateTime at) async {
    final TimeOfDay? time = await AppWheelPickerSheet.time(context, title: AppLocalizations.of(context).detailTime, initial: TimeOfDay.fromDateTime(at));

    return time == null ? null : DateTime(at.year, at.month, at.day, time.hour, time.minute);
  }
}

/// Title, the editor, then Cancel and Save pinned under it.
class _EditFrame extends StatelessWidget {
  const _EditFrame({required this.title, required this.child, required this.onSave});

  final String title;
  final Widget child;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * AppSheet.maxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          Flexible(child: SingleChildScrollView(child: child)),
          AppBottomActions(
            inset: false,
            actions: <Widget>[
              AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
              AppButton(label: l10n.commonSave, onPressed: onSave),
            ],
          ),
        ],
      ),
    );
  }
}

/// Expense or income on top, that kind's categories below; switching kind moves the transaction too.
class _CategoryEditor extends ConsumerStatefulWidget {
  const _CategoryEditor({required this.kind, required this.at, this.selectedId});

  final CategoryKind kind;
  final DateTime at;

  /// The category in use, marked while its kind is shown.
  final String? selectedId;

  @override
  ConsumerState<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends ConsumerState<_CategoryEditor> {
  late CategoryKind _kind = widget.kind;
  Category? _picked;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = MonthUtils.keyOf(widget.at);
    // Both kinds are watched: the two grids share one height, the taller one's, so Chi / Thu never resizes the sheet.
    final Map<CategoryKind, List<Category>> byKind = <CategoryKind, List<Category>>{
      for (final CategoryKind kind in <CategoryKind>[CategoryKind.expense, CategoryKind.income])
        kind: ref.watch(monthCategoriesProvider((monthKey, kind))).value ?? const <Category>[],
    };
    final List<Category> categories = byKind[_kind]!;
    final String? selectedId = _picked?.id ?? (_kind == widget.kind ? widget.selectedId : null);
    final Category? chosen = _picked ?? categories.where((Category c) => c.id == selectedId).firstOrNull;

    return _EditFrame(
      title: l10n.editCategoryTitle,
      onSave: chosen == null ? null : () => Navigator.of(context).pop(chosen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSegmented<CategoryKind>(
            segments: <AppSegment<CategoryKind>>[
              AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
              AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
            ],
            selected: _kind,
            onChanged: (CategoryKind kind) => setState(() {
              _kind = kind;
              _picked = null;
            }),
          ),
          SizedBox(height: AppSpacing.h16),
          AppSwitchViews<CategoryKind>(
            selected: _kind,
            views: <CategoryKind, Widget>{
              for (final CategoryKind kind in byKind.keys)
                kind: CategoryGrid(
                  categories: byKind[kind]!,
                  selectedId: kind == _kind ? selectedId : null,
                  addLabel: l10n.addNewCategory,
                  onSelected: (Category category) => setState(() => _picked = category),
                  onAdd: () {
                    // The router is looked up before the sheet closes and its context goes away.
                    final GoRouter router = GoRouter.of(context);

                    Navigator.of(context).pop();
                    router.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}');
                  },
                ),
            },
          ),
        ],
      ),
    );
  }
}

/// A single choice, so a tap applies it and closes the sheet; there is nothing to save. A switch moves between the
/// banks, wallets and the credit lines, opening on the tab the source in use is on. Hidden sources are left out.
class _WalletEditor extends ConsumerStatefulWidget {
  const _WalletEditor({required this.wallets, required this.current});

  /// Popped by the Add source button; never a wallet id. The credit tab pops [addNewCard].
  static const String addNew = '+';
  static const String addNewCard = '+card';

  final List<Wallet> wallets;
  final String current;

  @override
  ConsumerState<_WalletEditor> createState() => _WalletEditorState();
}

class _WalletEditorState extends ConsumerState<_WalletEditor> {
  late WalletTab _tab = switch (widget.wallets.where((Wallet w) => w.id == widget.current).firstOrNull) {
    final Wallet current => WalletTab.of(current),
    null => WalletTab.wallet,
  };

  bool get _credit => _tab == WalletTab.credit;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> offered = WalletGroup.offered(widget.wallets, keep: <String>[widget.current]);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * AppSheet.maxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.editWalletTitle, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          AppSegmented<WalletTab>(
            segments: <AppSegment<WalletTab>>[
              AppSegment<WalletTab>(WalletTab.bank, l10n.walletsTabBank),
              AppSegment<WalletTab>(WalletTab.wallet, l10n.walletsTabWallet),
              AppSegment<WalletTab>(WalletTab.credit, l10n.walletsTabCredit),
            ],
            selected: _tab,
            onChanged: (WalletTab tab) => setState(() => _tab = tab),
          ),
          SizedBox(height: AppSpacing.h16),
          Flexible(
            child: SingleChildScrollView(
              // Both tabs are laid out, so the sheet keeps the taller one's height while switching.
              child: AppSwitchViews<WalletTab>(
                selected: _tab,
                views: <WalletTab, Widget>{
                  for (final WalletTab tab in WalletTab.values) tab: _list(context, offered.where((Wallet w) => WalletTab.of(w) == tab).toList(), credit: tab == WalletTab.credit),
                },
              ),
            ),
          ),
          // Pinned under the list, the way the Sources screen pins it.
          AppBottomActions(
            inset: false,
            actions: <Widget>[
              AppButton(
                label: _credit ? l10n.walletAddCard : l10n.walletAdd,
                icon: AppIcons.add,
                onPressed: () => Navigator.of(context).pop(_credit ? _WalletEditor.addNewCard : _WalletEditor.addNew),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// One tab's sources in a card: parts apart by a full-width line, rows within a part by an inset one.
  Widget _list(BuildContext context, List<Wallet> wallets, {required bool credit}) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<List<Wallet>> parts = WalletGroup.split(wallets);
    final String? defaultId = ref.watch(defaultWalletProvider);

    return AppCard(
      child: parts.isEmpty
          ? AppEmptyState(kind: AppEmptyKind.inline, title: credit ? l10n.walletsNoCardShown : l10n.walletsNoneShown)
          : Column(
              children: <Widget>[
                for (final (int partIndex, List<Wallet> part) in parts.indexed)
                  for (final (int rowIndex, Wallet wallet) in part.indexed) ...<Widget>[
                    if (rowIndex > 0) const AppDivider() else if (partIndex > 0) const AppDivider(),
                    // Its icon before the name, the way Settings lists its links; the whole row is the tap target.
                    Semantics(
                      selected: wallet.id == widget.current,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(wallet.id),
                        child: Padding(
                          padding: EdgeInsets.only(left: AppSpacing.w16),
                          child: Row(
                            children: <Widget>[
                              WalletMark(walletId: wallet.id, credit: wallet.isCredit),
                              Expanded(
                                child: AppRow(
                                  label: wallet.name,
                                  emphasized: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      if (wallet.id == defaultId) AppTagPill(label: l10n.walletDefault),
                                      if (wallet.id == widget.current) ...<Widget>[SizedBox(width: AppSpacing.w8), AppIcon(AppIcons.check, color: palette.primary)],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
              ],
            ),
    );
  }
}
