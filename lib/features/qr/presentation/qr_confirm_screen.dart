import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/id_utils.dart';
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
import '../../categories/presentation/category_grid.dart';
import '../../categories/providers.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../../fixed_bills/providers.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/presentation/widgets/wallet_picker.dart';
import '../../transactions/providers.dart';
import '../domain/bank_directory.dart';
import '../domain/viet_qr.dart';
import '../providers.dart';

/// Confirm payment (04): payee, amount, category, wallet, the fixed bill switch, then save as pending and open the bank app.
class QrConfirmScreen extends ConsumerStatefulWidget {
  const QrConfirmScreen({super.key, required this.qr, this.bill});

  final VietQr qr;

  /// Set when paying a saved fixed bill.
  final SavedQr? bill;

  @override
  ConsumerState<QrConfirmScreen> createState() => _QrConfirmScreenState();
}

class _QrConfirmScreenState extends ConsumerState<QrConfirmScreen> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  SavedQr? _bill;
  String? _categoryId;
  String? _walletId;
  bool _showErrors = false;
  bool _saving = false;

  VietQr get _qr => widget.qr;

  /// A code that carries its own amount is paid as is.
  bool get _amountLocked => _qr.amount != null;

  @override
  void initState() {
    super.initState();
    _bill = widget.bill;
    final SavedQr? bill = widget.bill;
    final int? prefill = _qr.amount ?? (bill == null || bill.amountMode == AmountMode.ask ? null : bill.amount);

    if (prefill != null) _amount.text = MoneyUtils.format(prefill);
    _note.text = _qr.purpose ?? '';
    _categoryId = bill?.categoryId;
    _walletId = bill?.walletId ?? BankDirectory.byBin(_qr.bankBin)?.walletId;
    if (_categoryId == null) _suggestCategory();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _suggestCategory() async {
    final MerchantCategoryRow? remembered = await ref.read(merchantRepositoryProvider).lookup(_qr.merchantKey);

    if (remembered != null && mounted && _categoryId == null) setState(() => _categoryId = remembered.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = MonthUtils.currentKey();
    final List<Category> categories = ref.watch(monthCategoriesProvider((monthKey, CategoryKind.expense))).value ?? const <Category>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final String walletId = wallets.any((Wallet w) => w.id == _walletId) ? _walletId! : (wallets.isEmpty ? '' : wallets.first.id);
    final BankApp? payBank = BankDirectory.byWallet(walletId);
    final bool missingAmount = (MoneyUtils.parse(_amount.text) ?? 0) == 0;
    final String payee = _bill?.name ?? _qr.accountName ?? BankDirectory.byBin(_qr.bankBin)?.name ?? _qr.bankBin;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(tooltip: l10n.commonClose, onPressed: () => context.pop(), icon: const AppIcon(AppIcons.close, size: AppIconSize.large)),
        title: Text(l10n.confirmTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  _Payee(name: payee, qr: _qr),
                  SizedBox(height: AppSpacing.h24),
                  Text(l10n.addAmountLabel, style: AppTypography.overline(palette)),
                  SizedBox(height: AppSpacing.h8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: _amountLocked
                            ? Text(_amount.text, style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular))
                            : AppTextField(
                                controller: _amount,
                                autofocus: _amount.text.isEmpty,
                                hint: '0',
                                keyboardType: TextInputType.number,
                                inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                                errorText: _showErrors && missingAmount ? l10n.addAmountMissing : null,
                                style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular),
                                onChanged: (String _) => setState(() {}),
                              ),
                      ),
                      SizedBox(width: AppSpacing.w8),
                      Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: palette.muted)),
                    ],
                  ),
                  SizedBox(height: AppSpacing.h24),
                  CategoryGrid(
                    categories: categories,
                    selectedId: _categoryId,
                    addLabel: l10n.addNewCategory,
                    onSelected: (Category category) => setState(() => _categoryId = category.id),
                    onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${CategoryKind.expense.name}'),
                  ),
                  if (_showErrors && _categoryId == null) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addCategoryMissing)],
                  SizedBox(height: AppSpacing.h24),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.addWallet,
                          trailing: WalletPicker(wallets: wallets, selectedId: walletId, onChanged: (String id) => setState(() => _walletId = id)),
                        ),
                        const AppDivider(),
                        Padding(
                          padding: EdgeInsets.all(AppSpacing.w12),
                          child: AppTextField(controller: _note, hint: '${l10n.addNote} · ${l10n.addNoteHint}', textInputAction: TextInputAction.done),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.h12),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.confirmFixedSwitch,
                          subtitle: _qr.isOneTime ? l10n.qrOneTime : l10n.confirmFixedSwitchBody,
                          emphasized: true,
                          trailing: _qr.isOneTime
                              ? null
                              : AppSwitch(value: _bill != null, semanticLabel: l10n.confirmFixedSwitch, onChanged: (bool on) => _setFixed(on, payee, walletId)),
                        ),
                        if (_bill != null) ...<Widget>[
                          const AppDivider(),
                          AppRow(label: l10n.confirmEditFixed, onTap: _editFixed, trailing: AppIcon(AppIcons.chevron, color: palette.muted)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h16),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: payBank == null ? l10n.confirmPayNoBank : l10n.confirmPayButton(payBank.name),
                  icon: AppIcons.bank,
                  onPressed: _saving ? null : () => _pay(walletId, categories),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

