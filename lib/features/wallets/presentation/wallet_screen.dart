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
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/data/default_wallets.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import '../../transactions/providers.dart';
import '../domain/credit_card.dart';
import '../domain/wallet_repository.dart';
import '../providers.dart';

/// One source. A credit card shows what is owed on it, lets the user set that figure in place ("Update balance"),
/// lists its payments and pays it (Pay card opens a card payment transaction onto it). A source the user added can be deleted.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  final TextEditingController _owed = TextEditingController();

  /// Set once the user types a new debt; the save button shows only then.
  bool _editing = false;
  bool _saving = false;

  @override
  void dispose() {
    _owed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Wallet? wallet = (ref.watch(walletsProvider).value ?? const <Wallet>[]).where((Wallet w) => w.id == widget.id).firstOrNull;

    if (wallet == null) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: AppHeaderBar(title: l10n.walletsTitle),
      );
    }
    final bool isDefault = ref.watch(defaultWalletProvider) == wallet.id;
    final CreditCard? card = (ref.watch(creditCardsProvider).value ?? const <CreditCard>[]).where((CreditCard c) => c.wallet.id == wallet.id).firstOrNull;
    final List<TransactionRecord> payments = wallet.isCredit
        ? ref.watch(cardPaymentsProvider(wallet.id)).value ?? const <TransactionRecord>[]
        : const <TransactionRecord>[];
    final bool custom = !DefaultWallets.isSeeded(wallet.id);

    // The field shows the debt now until the user starts typing a new one.
    if (card != null && !_editing) _owed.text = MoneyUtils.format(card.owed);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: wallet.name),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  // A credit card's debt is its amount: first on the screen.
                  if (card != null) ...<Widget>[
                    AppCardSection(
                      title: l10n.walletOwedNow,
                      child: Column(
                        children: <Widget>[
                          AppAmountRow(
                            label: l10n.walletOwed,
                            kind: AmountKind.plain,
                            emphasized: true,
                            editable: true,
                            controller: _owed,
                            onChanged: (String _) => setState(() => _editing = true),
                          ),
                          if (_editing) ...<Widget>[
                            const AppDivider(),
                            Padding(
                              padding: EdgeInsets.all(AppSpacing.w12),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: AppButton(
                                      label: l10n.commonCancel,
                                      variant: AppButtonVariant.secondary,
                                      onPressed: () => setState(() => _editing = false),
                                    ),
                                  ),
                                  SizedBox(width: AppSpacing.actionGap),
                                  Expanded(
                                    child: AppButton(label: l10n.walletUpdateOwed, onPressed: _saving ? null : () => _saveOwed(card)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.sectionGap),
                  ],
                  AppCardSection(
                    title: l10n.walletCardHeader,
                    child: Column(
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.all(AppSpacing.w16),
                          child: Row(
                            children: <Widget>[
                              WalletMark(walletId: wallet.id, credit: wallet.isCredit),
                              SizedBox(width: AppSpacing.w12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(wallet.name, style: AppTypography.title(palette)),
                                    Text(wallet.isCredit ? l10n.walletKindCredit : l10n.walletKindStandard, style: AppTypography.caption(palette)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Cash is always offered; any other source can leave the pickers. The label says the state: Show or Hide.
                        if (wallet.id != DefaultWallets.cashId) ...<Widget>[
                          const AppDivider(),
                          AppRow(
                            label: wallet.hidden ? l10n.walletHiddenInPickers : l10n.walletShownInPickers,
                            trailing: AppSwitch(
                              value: !wallet.hidden,
                              semanticLabel: l10n.walletShownInPickers,
                              onChanged: (bool shown) => _setShown(wallet, shown),
                            ),
                          ),
                        ],
                        // The source picked first when recording; a hidden one cannot be it.
                        const AppDivider(),
                        AppDimmed(
                          enabled: !wallet.hidden,
                          child: AppRow(
                            label: l10n.walletDefault,
                            trailing: AppSwitch(
                              value: isDefault,
                              semanticLabel: l10n.walletDefault,
                              onChanged: (bool on) => _setDefault(wallet, on),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (card != null) ...<Widget>[
                    SizedBox(height: AppSpacing.sectionGap),
                    AppCardSection(
                      title: l10n.walletPayments,
                      child: payments.isEmpty
                          ? AppEmptyState(kind: AppEmptyKind.inline, title: l10n.walletNoPayments)
                          : Column(
                              children: <Widget>[
                                for (final (int index, TransactionRecord record) in payments.indexed) ...<Widget>[
                                  if (index > 0) const AppDivider(),
                                  TransactionTile(record: record, onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${record.id}')),
                                ],
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ),
            if (card != null || custom)
              AppBottomActions(
                actions: <Widget>[
                  if (custom) AppButton(label: l10n.commonDelete, variant: AppButtonVariant.danger, icon: AppIcons.delete, onPressed: () => _delete(wallet)),
                  if (card != null)
                    AppButton(
                      label: l10n.walletPayCard,
                      icon: AppIcons.creditCard,
                      onPressed: () => context.push('${AppRoutes.add}?${AppRoutes.toWalletParam}=${wallet.id}'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveOwed(CreditCard card) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    setState(() => _saving = true);
    try {
      await ref.read(walletRepositoryProvider).setOwed(card.wallet.id, MoneyUtils.parse(_owed.text) ?? 0);
      await AppMotion.success();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _editing = false;
      });
      AppNotice(message: l10n.walletOwedSaved).show(context);
    } catch (error) {
      // Logged with its stack by the repository.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _setDefault(Wallet wallet, bool on) async {
    try {
      await ref.read(defaultWalletProvider.notifier).set(on ? wallet.id : null);
      await AppMotion.selection();
    } catch (error) {
      // Logged with its stack by the controller.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _setShown(Wallet wallet, bool shown) async {
    try {
      await ref.read(walletRepositoryProvider).setHidden(wallet.id, hidden: !shown);
      // A hidden source leaves the pickers, so it stops being the default.
      if (!shown && ref.read(defaultWalletProvider) == wallet.id) await ref.read(defaultWalletProvider.notifier).set(null);
      await AppMotion.selection();
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _delete(Wallet wallet) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(
      title: l10n.walletDeleteTitle,
      body: l10n.walletDeleteBody,
      confirmLabel: l10n.commonDelete,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !mounted) return;
    try {
      final WalletDeleteBlock? block = await ref.read(walletRepositoryProvider).delete(wallet.id);

      if (!mounted) return;
      if (block != null) {
        await AppMotion.failure();
        if (mounted) AppNotice(message: l10n.walletInUse, kind: AppNoticeKind.error).show(context);

        return;
      }
      context.pop();
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}
