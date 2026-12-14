import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../domain/credit_card.dart';
import '../domain/wallet_group.dart';
import '../providers.dart';

/// Every source of money, seeded and added, in the order they are offered everywhere; a credit card shows what is
/// owed on it. A switch moves between the banks, Ví (cash, e-wallets, added sources) and the credit lines. Each tab lists its shown sources,
/// then the hidden ones, which a tap on their eye shows again. Tap one for its page. Edit mode, entered with "Sửa"
/// or by holding a row, gives each shown row a handle and lets it move as soon as it is dragged, as the categories
/// grid does; "Xong" leaves it.
class WalletsScreen extends ConsumerStatefulWidget {
  const WalletsScreen({super.key});

  @override
  ConsumerState<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends ConsumerState<WalletsScreen> {
  /// The order just dropped, shown until the saved order comes back so the row does not jump back first.
  List<String>? _order;

  bool _editing = false;

  WalletTab _tab = WalletTab.bank;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> saved = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Map<String, int> owed = <String, int>{for (final CreditCard card in ref.watch(creditCardsProvider).value ?? const <CreditCard>[]) card.wallet.id: card.owed};
    final Map<String, Wallet> byId = <String, Wallet>{for (final Wallet w in saved) w.id: w};
    final List<String>? order = _order;
    final List<Wallet> wallets = order != null && order.length == saved.length ? order.map((String id) => byId[id]).whereType<Wallet>().toList() : saved;
    final List<Wallet> tab = wallets.where((Wallet w) => WalletTab.of(w) == _tab).toList();
    final List<List<Wallet>> shown = WalletGroup.split(tab.where((Wallet w) => !w.hidden).toList());
    final List<Wallet> hidden = tab.where((Wallet w) => w.hidden).toList();
    final Radius corner = Radius.circular(AppSpacing.r24);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(
        title: l10n.walletsTitle,
        large: true,
        actions: <Widget>[
          TextButton(
            onPressed: () => setState(() => _editing = !_editing),
            child: Text(_editing ? l10n.categoriesDone : l10n.commonEdit, style: AppTypography.bodyStrong(palette).copyWith(color: palette.primary)),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, 0),
              sliver: SliverToBoxAdapter(
                child: AppSegmented<WalletTab>(
                  segments: <AppSegment<WalletTab>>[
                    AppSegment<WalletTab>(WalletTab.bank, l10n.walletsTabBank),
                    AppSegment<WalletTab>(WalletTab.wallet, l10n.walletsTabWallet),
                    AppSegment<WalletTab>(WalletTab.credit, l10n.walletsTabCredit),
                  ],
                  selected: _tab,
                  onChanged: (WalletTab tab) => setState(() => _tab = tab),
                ),
              ),
            ),
            // The shown sources in one titled card (cash apart from the e-wallets by a full-width line), then the hidden ones.
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.sectionGap, AppSpacing.gutter, 0),
              sliver: SliverMainAxisGroup(
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: AppSectionHeader(
                      switch (_tab) {
                        WalletTab.wallet => l10n.walletsWalletHeader,
                        WalletTab.bank => l10n.walletsBankHeader,
                        WalletTab.credit => l10n.walletsCreditHeader,
                      },
                      // How the list works, for the mode it is in, behind the info icon.
                      info: AppInfoButton(
                        title: l10n.walletsTitle,
                        message: _editing ? l10n.walletsEditHint : '${l10n.walletsReorderHint} ${l10n.walletsDefaultHint} ${l10n.walletsHiddenHint} ${l10n.walletsIntro}',
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: AppSpacing.h12)),
                  DecoratedSliver(
                    // Drawn as AppCard draws a card.
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.all(corner),
                      border: palette.surface == palette.background ? Border.all(color: palette.line, width: AppSpacing.hairline) : null,
                    ),
                    sliver: shown.isEmpty
                        ? SliverToBoxAdapter(child: AppEmptyState(kind: AppEmptyKind.inline, title: _tab == WalletTab.credit ? l10n.walletsNoCardShown : l10n.walletsNoneShown))
                        : SliverMainAxisGroup(
                            slivers: <Widget>[
                              for (final (int part, List<Wallet> group) in shown.indexed) ...<Widget>[
                                if (part > 0) const SliverToBoxAdapter(child: AppDivider()),
                                _groupList(group, owed, top: part == 0, bottom: part == shown.length - 1, corner: corner),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
            if (hidden.isNotEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.sectionGap, AppSpacing.gutter, 0),
                sliver: SliverToBoxAdapter(
                  child: AppCardSection(
                    title: l10n.walletsHiddenHeader,
                    child: Column(
                      children: <Widget>[
                        for (final (int index, Wallet wallet) in hidden.indexed) ...<Widget>[
                          if (index > 0) const AppDivider(),
                          _WalletRow(wallet: wallet, owed: owed[wallet.id], editing: false, onShow: () => _show(wallet)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.h16)),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[AppButton(label: l10n.walletAdd, icon: AppIcons.add, onPressed: () => context.push<String>(AppRoutes.addWallet))],
      ),
    );
  }

  /// One part's rows, reorderable among themselves. [top] and [bottom] say whether it opens or closes the card,
  /// whose rounded corners its first and last rows then keep.
  Widget _groupList(List<Wallet> group, Map<String, int> owed, {required bool top, required bool bottom, required Radius corner}) {
    final AppPalette palette = context.palette;
    // Read while building, not in the list's item builder.
    final String? defaultId = ref.watch(defaultWalletProvider);

    return SliverReorderableList(
      itemCount: group.length,
      onReorderStart: (int _) {
        // Holding a row into edit mode is felt firmly, once; a row moved in edit mode only clicks.
        if (_editing) {
          AppMotion.selection();
        } else {
          AppMotion.hold();
          setState(() => _editing = true);
        }
      },
      onReorderItem: (int from, int to) => _reorder(group, from, to),
      // The lifted row stays flat: an edge, no shadow (owner's rule: nothing hovers).
      proxyDecorator: (Widget child, int _, Animation<double> _) => Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(corner), side: BorderSide(color: palette.line, width: AppSpacing.hairline)),
        child: child,
      ),
      itemBuilder: (BuildContext context, int index) {
        final Wallet wallet = group[index];
        final Widget row = Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.vertical(
            top: top && index == 0 ? corner : Radius.zero,
            bottom: bottom && index == group.length - 1 ? corner : Radius.zero,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              if (index > 0) const AppDivider(),
              _WalletRow(wallet: wallet, owed: owed[wallet.id], editing: _editing, isDefault: defaultId == wallet.id),
            ],
          ),
        );

        // In edit mode a row moves as soon as it is dragged; otherwise it has to be held first. The drag itself
        // belongs to the list, so swapping the listener when edit mode starts mid-hold keeps it.
        return KeyedSubtree(
          key: ValueKey<String>(wallet.id),
          child: _editing ? ReorderableDragStartListener(index: index, child: row) : ReorderableDelayedDragStartListener(index: index, child: row),
        );
      },
    );
  }

  /// Moves a shown row within its part, then saves every source in part order, so the order is the same everywhere.
  /// The part's hidden sources keep their place after its shown ones.
  Future<void> _reorder(List<Wallet> group, int from, int to) async {
    final List<Wallet> moved = List<Wallet>.of(group);

    moved.insert(to, moved.removeAt(from));
    final List<Wallet> all = <Wallet>[
      for (final List<Wallet> part in WalletGroup.split(ref.read(walletsProvider).value ?? const <Wallet>[]))
        ...(WalletGroup.of(part.first) == WalletGroup.of(moved.first) ? <Wallet>[...moved, ...part.where((Wallet w) => w.hidden)] : part),
    ];
    final List<String> ids = all.map((Wallet w) => w.id).toList();

    setState(() => _order = ids);
    try {
      await ref.read(walletRepositoryProvider).reorder(ids);
    } finally {
      if (mounted) setState(() => _order = null);
    }
  }

  /// Puts a hidden source back in the pickers; it joins the shown card at its place in the order.
  Future<void> _show(Wallet wallet) async {
    try {
      await ref.read(walletRepositoryProvider).setHidden(wallet.id, hidden: false);
      await AppMotion.success();
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// One source: its mark and name, a card's debt, and the way to its page.
class _WalletRow extends StatelessWidget {
  const _WalletRow({required this.wallet, required this.owed, required this.editing, this.isDefault = false, this.onShow});

  final Wallet wallet;

  /// The source picked first when recording: tagged under its name.
  final bool isDefault;
  final int? owed;

  /// For a hidden source: its eye shows it again, in place of the chevron.
  final VoidCallback? onShow;

  /// In edit mode the row is for moving: no page to open, a handle in place of the chevron.
  final bool editing;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: editing ? null : () => context.push('${AppRoutes.wallet}?${AppRoutes.idParam}=${wallet.id}'),
      child: Padding(
        padding: EdgeInsets.only(left: AppSpacing.w16),
        child: Row(
          children: <Widget>[
            WalletMark(walletId: wallet.id, credit: wallet.isCredit),
            Expanded(
              child: AppRow(
                label: wallet.name,
                emphasized: true,
                subtitle: switch (<String>[if (wallet.isCredit) l10n.walletKindCredit, if (isDefault) l10n.walletDefault]) {
                  final List<String> notes when notes.isNotEmpty => notes.join(' · '),
                  _ => null,
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (owed case final int debt)
                      Text('${MoneyUtils.format(debt)}${l10n.currencySuffix}', style: AppTypography.amount(palette).copyWith(color: debt > 0 ? palette.expense : palette.muted)),
                    SizedBox(width: AppSpacing.w4),
                    if (onShow case final VoidCallback show)
                      IconButton(
                        onPressed: show,
                        tooltip: l10n.walletShow,
                        icon: AppIcon(AppIcons.visible, color: palette.primary),
                      )
                    else if (editing)
                      Semantics(label: l10n.walletsDragHandle, child: AppIcon(AppIcons.drag, color: palette.muted))
                    else
                      AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
