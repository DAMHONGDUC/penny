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
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_floating_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_reorder.dart';
import '../../../core/widgets/app_tag_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../domain/credit_card.dart';
import '../domain/wallet_group.dart';
import '../providers.dart';

/// Every source in the order offered everywhere, by tab (banks, wallets, credit); hidden ones follow, a tap on the eye shows them.
/// Holding a shown row moves it within its part.
class WalletsScreen extends ConsumerStatefulWidget {
  const WalletsScreen({super.key});

  @override
  ConsumerState<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends ConsumerState<WalletsScreen> {
  WalletTab _tab = WalletTab.account;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Map<String, int> owed = <String, int>{for (final CreditCard card in ref.watch(creditCardsProvider).value ?? const <CreditCard>[]) card.wallet.id: card.owed};
    final List<Wallet> tab = wallets.where((Wallet w) => WalletTab.of(w) == _tab).toList();
    final List<List<Wallet>> shown = WalletGroup.split(tab.where((Wallet w) => !w.hidden).toList());
    final List<Wallet> hidden = tab.where((Wallet w) => w.hidden).toList();
    final String? defaultId = ref.watch(defaultWalletProvider);
    final Radius corner = Radius.circular(AppSpacing.r24);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(
        title: l10n.walletsTitle,
        large: true,
      ),
      body: AppFloatingAdd(
        label: l10n.walletAdd,
        onAdd: () => context.push<String>(AppRoutes.addWallet),
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, 0),
                sliver: SliverToBoxAdapter(
                  child: AppSegmented<WalletTab>(
                    segments: <AppSegment<WalletTab>>[
                      AppSegment<WalletTab>(WalletTab.account, l10n.walletsTabAccounts),
                      AppSegment<WalletTab>(WalletTab.credit, l10n.walletsTabCredit),
                    ],
                    selected: _tab,
                    onChanged: (WalletTab tab) => setState(() => _tab = tab),
                  ),
                ),
              ),
              // The shown sources in one titled card (cash, the e-wallets and the banks apart by full-width lines), then the hidden ones.
              SliverPadding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.sectionGap, AppSpacing.gutter, 0),
                sliver: SliverMainAxisGroup(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: AppSectionHeader(
                        switch (_tab) {
                          WalletTab.account => l10n.walletsAccountsHeader,
                          WalletTab.credit => l10n.walletsCreditHeader,
                        },
                        // How the list works, behind the info icon.
                        info: AppInfoButton(
                          title: l10n.walletsTitle,
                          message: '${l10n.walletsReorderHint} ${l10n.walletsDefaultHint} ${l10n.walletsHiddenHint} ${l10n.walletsIntro}',
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: AppSpacing.h4)),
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
                                  AppReorderList<Wallet>(
                                    items: group,
                                    idOf: (Wallet wallet) => wallet.id,
                                    itemBuilder: (Wallet wallet) {
                                      return _WalletRow(wallet: wallet, owed: owed[wallet.id], isDefault: defaultId == wallet.id);
                                    },
                                    onReorder: _reorder,
                                    roundTop: part == 0,
                                    roundBottom: part == shown.length - 1,
                                  ),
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
                            _WalletRow(wallet: wallet, owed: owed[wallet.id], onShow: () => _show(wallet)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(child: SizedBox(height: AppFloatingButton.clearance(context, overBar: false))),
            ],
          ),
        ),
      ),
    );
  }

  /// Saves every source in part order after [moved], one part's shown rows, changed order; the order is the same everywhere.
  /// The part's hidden sources keep their place after its shown ones.
  Future<void> _reorder(List<Wallet> moved) {
    final List<Wallet> all = <Wallet>[
      for (final List<Wallet> part in WalletGroup.split(ref.read(walletsProvider).value ?? const <Wallet>[]))
        ...(WalletGroup.of(part.first) == WalletGroup.of(moved.first) ? <Wallet>[...moved, ...part.where((Wallet w) => w.hidden)] : part),
    ];

    return ref.read(walletRepositoryProvider).reorder(all.map((Wallet w) => w.id).toList());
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
  const _WalletRow({required this.wallet, required this.owed, this.isDefault = false, this.onShow});

  final Wallet wallet;

  /// The source picked first when recording: tagged under its name.
  final bool isDefault;
  final int? owed;

  /// For a hidden source: its eye shows it again, in place of the chevron.
  final VoidCallback? onShow;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: () => context.push('${AppRoutes.wallet}?${AppRoutes.idParam}=${wallet.id}'),
      child: Padding(
        padding: EdgeInsets.only(left: AppSpacing.w16),
        child: Row(
          children: <Widget>[
            WalletMark(walletId: wallet.id, credit: wallet.isCredit),
            Expanded(
              child: AppRow(
                label: wallet.name,
                emphasized: true,
                subtitle: wallet.isCredit ? l10n.walletKindCredit : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // The default source stands out with its tag, the same one the source sheet shows.
                    if (isDefault) ...<Widget>[AppTagPill(label: l10n.walletDefault), SizedBox(width: AppSpacing.w8)],
                    if (owed case final int debt)
                      Text('${MoneyUtils.format(debt)}${l10n.currencySuffix}', style: AppTypography.amount(palette).copyWith(color: debt > 0 ? palette.expense : palette.muted)),
                    SizedBox(width: AppSpacing.w4),
                    if (onShow case final VoidCallback show)
                      IconButton(
                        onPressed: show,
                        tooltip: l10n.walletShow,
                        icon: AppIcon(AppIcons.visible, color: palette.primary),
                      )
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
