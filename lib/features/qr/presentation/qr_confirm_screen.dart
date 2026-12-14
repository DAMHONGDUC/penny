import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../payment_methods/presentation/wallet_mark.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/platform/photo_library.dart';
import '../../fixed_bills/presentation/qr_picture.dart';
import '../domain/vietqr_builder.dart';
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
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_chip_strip.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_edit_highlight.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../../fixed_bills/domain/saved_qr.dart';
import '../../fixed_bills/providers.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../wallets/presentation/wallet_chips.dart';
import '../../transactions/providers.dart';
import '../domain/bank_directory.dart';
import '../domain/merchant_repository.dart';
import '../domain/payment_qr.dart';
import '../providers.dart';

/// Confirm payment (04): payee, amount, category, wallet, the fixed bill switch, then save as pending and open the bank app.
class QrConfirmScreen extends ConsumerStatefulWidget {
  const QrConfirmScreen({super.key, required this.qr, this.bill});

  final PaymentQr qr;

  /// Set when paying a saved fixed bill.
  final SavedQr? bill;

  @override
  ConsumerState<QrConfirmScreen> createState() => _QrConfirmScreenState();
}

class _QrConfirmScreenState extends ConsumerState<QrConfirmScreen> {
  final TextEditingController _amount = TextEditingController();
  final FocusNode _amountFocus = FocusNode();
  final TextEditingController _note = TextEditingController();
  SavedQr? _bill;
  String? _categoryId;
  String? _walletId;
  bool _showErrors = false;
  bool _saving = false;

  PaymentQr get _qr => widget.qr;

  /// A code that carries its own amount is paid as is; a fixed bill's amount is this period's, so it stays editable.
  bool get _amountLocked => _qr.amount != null && _bill == null;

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
    _amountFocus.dispose();
    _note.dispose();
    super.dispose();
  }

  /// The category came from the last payment to this payee, not from the user; the row says so.
  bool _suggested = false;

  Future<void> _suggestCategory() async {
    final RememberedPayee? remembered = await ref.read(merchantRepositoryProvider).lookup(_qr.merchantKey);

    if (remembered != null && mounted && _categoryId == null) {
      setState(() {
        _categoryId = remembered.categoryId;
        _suggested = true;
      });
    }
  }

  /// The amount card's content: the whole card starts the edit and tints while typed, unless the code fixed the amount.
  Widget _amountTap(Widget child) => _amountLocked ? child : AppEditHighlight(focusNode: _amountFocus, controller: _amount, child: child);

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
    final Category? category = categories.where((Category c) => c.id == _categoryId).firstOrNull;
    final String payee = _bill?.name ?? _qr.payeeName ?? BankDirectory.byBin(_qr.bankBin)?.name ?? l10n.confirmPayeeUnknown;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(
        title: l10n.confirmTitle,
        // Once the code is a fixed bill, editing that bill is a screen-level action, in the bar.
        actions: <Widget>[if (_bill != null) AppRoundButton(icon: AppIcons.edit, label: l10n.commonEdit, onTap: () => unawaited(_editFixed()))],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  _Payee(name: payee, qr: _qr),
                  SizedBox(height: AppSpacing.h12),
                  // The amount in a card of its own: label, the figure, and where it came from.
                  // A tap anywhere on the card types the amount and tints it, unless the code fixed it.
                  AppCard(
                    child: _amountTap(
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20, vertical: AppSpacing.h16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(l10n.detailAmount, style: AppTypography.caption(palette)),
                            SizedBox(height: AppSpacing.h4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: <Widget>[
                                // A long figure shrinks to the card instead of running past it.
                                Flexible(
                                  child: _amountLocked
                                      ? FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(_amount.text, style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular)),
                                        )
                                      : IntrinsicWidth(
                                          child: AppTextField(
                                            controller: _amount,
                                            focusNode: _amountFocus,
                                            autofocus: _amount.text.isEmpty,
                                            plain: true,
                                            hint: '0',
                                            keyboardType: TextInputType.number,
                                            inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                                            style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular),
                                            onChanged: (String _) => setState(() {}),
                                          ),
                                        ),
                                ),
                                SizedBox(width: AppSpacing.w4),
                                Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: palette.muted)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_showErrors && missingAmount) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addAmountMissing)],
                  SizedBox(height: AppSpacing.h12),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.detailCategory,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              if (_suggested && category != null) ...<Widget>[
                                DecoratedBox(
                                  decoration: BoxDecoration(color: palette.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8, vertical: AppSpacing.h2),
                                    child: Text(l10n.confirmSuggested, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.w8),
                              ],
                              if (category == null)
                                Text(l10n.confirmPickCategory, style: AppTypography.bodyStrong(palette).copyWith(color: palette.muted))
                              else
                                _CategoryValue(category: category),
                            ],
                          ),
                        ),
                        // Picked in place, never in a sheet; a pick replaces any suggestion.
                        ChipStrip(
                          children: <Widget>[
                            for (final Category c in categories)
                              AppChoiceChip(
                                label: c.name,
                                leading: AppIcon(
                                  AppIcons.forCategory(c.iconKey),
                                  size: AppIconSize.small,
                                  color: palette.categoryColor(c.iconKey, tone: c.tone),
                                ),
                                selected: c.id == _categoryId,
                                onTap: () => setState(() {
                                  _categoryId = c.id;
                                  _suggested = false;
                                }),
                              ),
                            AppChoiceChip(
                              label: l10n.addNewCategory,
                              leading: AppIcon(AppIcons.add, size: AppIconSize.small, color: palette.muted),
                              selected: false,
                              onTap: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${CategoryKind.expense.name}'),
                            ),
                          ],
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.confirmPayFrom,
                          trailing: Text(wallets.where((Wallet w) => w.id == walletId).firstOrNull?.name ?? '', style: AppTypography.bodyStrong(palette)),
                        ),
                        WalletChips(selectedId: walletId, onChanged: (String id) => setState(() => _walletId = id)),
                        const AppDivider(),
                        AppRow(
                          label: l10n.addNote,
                          trailing: SizedBox(
                            width: AppSpacing.valueMaxWidth,
                            child: AppTextField(
                              controller: _note,
                              plain: true,
                              textAlign: TextAlign.end,
                              hint: l10n.addNoteHint,
                              textInputAction: TextInputAction.done,
                            ),
                          ),
                        ),
                        const AppDivider(),
                        // The switch; Sửa sits in the app bar once the bill exists. A one-time code only says why it cannot be one.
                        AppRow(
                          label: l10n.confirmFixedSwitch,
                          subtitle: _qr.isOneTime ? l10n.qrOneTime : null,
                          trailing: _qr.isOneTime
                              ? null
                              : AppSwitch(value: _bill != null, semanticLabel: l10n.confirmFixedSwitch, onChanged: (bool on) => _setFixed(on, payee, walletId)),
                        ),
                      ],
                    ),
                  ),
                  if (_showErrors && _categoryId == null) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addCategoryMissing)],
                ],
              ),
            ),
            // "Đã trả" records the payment as made, with no bank app; it is the main action when there is no bank to open.
            AppBottomActions(
              actions: <Widget>[
                AppButton(
                  label: l10n.confirmMarkPaid,
                  icon: AppIcons.check,
                  variant: payBank == null ? AppButtonVariant.primary : AppButtonVariant.secondary,
                  onPressed: _saving ? null : () => _markPaid(walletId, categories),
                ),
                if (payBank != null)
                  AppButton(label: l10n.confirmPayButton(payBank.name), icon: AppIcons.bank, onPressed: _saving ? null : () => _pay(walletId, categories)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setFixed(bool on, String payee, String walletId) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SavedQr? current = _bill;

    try {
      if (on) {
        final SavedQr bill = SavedQr(
          id: IdUtils.newId(),
          name: payee,
          iconKey: 'bills',
          payload: _qr.payload,
          payeeName: _qr.payeeName ?? '',
          amountMode: AmountMode.last,
          amount: MoneyUtils.parse(_amount.text),
          categoryId: _categoryId ?? 'bills',
          walletId: walletId,
          repeat: BillRepeat.none,
          createdAt: DateTime.now(),
        );

        await ref.read(savedQrRepositoryProvider).save(bill);
        setState(() => _bill = bill);

        return;
      }
      if (current == null) return;
      final bool confirmed = await AppConfirmDialog(
        title: l10n.confirmRemoveFixedTitle,
        body: l10n.fixedBillDeleteBody,
        confirmLabel: l10n.commonDelete,
        cancelLabel: l10n.commonCancel,
      ).show(context);

      if (!confirmed || !mounted) return;
      await ref.read(savedQrRepositoryProvider).delete(current.id);
      await ref.read(billReminderServiceProvider).reschedule(l10n);
      setState(() => _bill = null);
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _editFixed() async {
    final SavedQr? bill = _bill;

    if (bill == null) return;
    await context.push('${AppRoutes.fixedBill}?${AppRoutes.idParam}=${bill.id}');
    final SavedQr? updated = await ref.read(savedQrRepositoryProvider).get(bill.id);

    if (mounted) setState(() => _bill = updated);
  }

  Future<void> _pay(String walletId, List<Category> categories) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = MoneyUtils.parse(_amount.text) ?? 0;
    final Category? category = categories.where((Category c) => c.id == _categoryId).firstOrNull;

    if (amount == 0 || category == null) {
      setState(() => _showErrors = true);
      await AppMotion.failure();

      return;
    }
    setState(() => _saving = true);
    try {
      final String id = await ref
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              kind: CategoryKind.expense,
              amount: amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              categoryTone: category.tone,
              walletId: walletId,
              note: _note.text.trim(),
              title: _bill?.name ?? '',
              occurredAt: DateTime.now(),
              status: TransactionStatus.pending,
              savedQrId: _bill?.id,
            ),
            categories: categories,
            l10n: l10n,
          );

      // A bill with no code has no payee to remember a category for.
      if (_qr.payload.isNotEmpty) {
        await ref.read(merchantRepositoryProvider).remember(_qr.merchantKey, categoryId: category.id, displayName: _qr.payeeName ?? '');
      }
      ref.read(pendingPromptProvider.notifier).ask(id);
      await Clipboard.setData(ClipboardData(text: '$amount'));
      final bool inPhotos = await _qrToPhotos(amount);
      final bool opened = await _openBank(walletId);

      if (!mounted) return;
      final String message = !opened ? l10n.confirmBankMissing : (inPhotos ? l10n.confirmQrInPhotos : l10n.confirmAmountCopied);

      AppNotice(message: message, kind: opened ? AppNoticeKind.success : AppNoticeKind.error).show(context);
      context.go(AppRoutes.home);
    } catch (error) {
      // Logged with its stack where it failed.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.addSaveFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  /// "Đã trả": saved as paid now, no bank app and no "did you pay?" afterwards. A fixed bill's period is closed with it.
  Future<void> _markPaid(String walletId, List<Category> categories) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = MoneyUtils.parse(_amount.text) ?? 0;
    final Category? category = categories.where((Category c) => c.id == _categoryId).firstOrNull;
    final SavedQr? bill = _bill;

    if (amount == 0 || category == null) {
      setState(() => _showErrors = true);
      await AppMotion.failure();

      return;
    }
    final String note = _note.text.trim();
    final TransactionDraft draft = TransactionDraft(
      kind: CategoryKind.expense,
      amount: amount,
      categoryId: category.id,
      categoryName: category.name,
      categoryIcon: category.iconKey,
      categoryRole: category.role,
      categoryTone: category.tone,
      walletId: walletId,
      note: note,
      title: bill?.name ?? '',
      occurredAt: DateTime.now(),
      savedQrId: bill?.id,
    );

    setState(() => _saving = true);
    try {
      if (bill != null) {
        await ref.read(transactionActionsProvider).payBillNow(draft, bill, categories: categories, l10n: l10n);
      } else {
        await ref.read(transactionActionsProvider).add(draft, categories: categories, l10n: l10n);
      }
      if (_qr.payload.isNotEmpty) {
        await ref.read(merchantRepositoryProvider).remember(_qr.merchantKey, categoryId: category.id, displayName: _qr.payeeName ?? '');
      }
      await AppMotion.success();
      if (!mounted) return;
      AppNotice(message: l10n.confirmMarkedPaid, kind: AppNoticeKind.success).show(context);
      context.pop();
    } catch (error) {
      // Logged with its stack where it failed.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.addSaveFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  /// No bank app takes a transfer through a public link (Zalo's autofill is a private partner deal), but every one reads
  /// a VietQR from Photos. So the code, with the amount the user settled on, goes to Recents first; in the bank app
  /// Quét QR → Ảnh fills in bank, account, holder and amount. Add-only Photos access, asked here the first time.
  Future<bool> _qrToPhotos(int amount) async {
    final String? payload = VietQrBuilder.forPayment(_qr, amount);

    if (payload == null || !mounted || !await PermissionGuard.ensure(context, ref, AppPermission.photos)) return false;
    try {
      final PhotoSaveResult result = await PhotoLibrary.save(await QrPicture.png(payload), album: false);
      final bool saved = result != PhotoSaveResult.denied;

      AppLogger.info(LogFlow.qr, 'qr to photos for the bank app', <String, Object?>{'saved': saved, 'rebuilt': payload != _qr.payload});

      return saved;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.qr, 'qr to photos failed', error, stackTrace);

      return false;
    }
  }

  Future<bool> _openBank(String walletId) async {
    final Uri? link = BankDirectory.deeplink(walletId);

    if (link == null) return false;
    try {
      final bool opened = await launchUrl(link, mode: LaunchMode.externalApplication);

      AppLogger.info(LogFlow.qr, 'open bank', <String, Object?>{'wallet': walletId, 'opened': opened});

      return opened;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.qr, 'open bank failed', error, stackTrace, <String, Object?>{'wallet': walletId});

      return false;
    }
  }
}

/// Who receives the money, so the user can check it before paying; a bank transfer code also shows bank, account number and holder.
class _Payee extends StatelessWidget {
  const _Payee({required this.name, required this.qr});

  final String name;
  final PaymentQr qr;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? bin = qr.bankBin;
    final String? account = qr.accountNumber;
    final String? holder = qr.payeeName;

    // The one card on the screen in the brand tint: who gets the money is what the user must check first.
    return AppCard(
      color: palette.accentSoft,
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.w20, AppSpacing.h16, AppSpacing.w20, AppSpacing.h12),
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSpacing.categoryCircle,
                  height: AppSpacing.categoryCircle,
                  decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                      style: AppTypography.title(palette).copyWith(color: palette.onPrimary),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(
                  child: Semantics(
                    label: '${l10n.confirmTo} $name',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l10n.confirmTo, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                        SizedBox(height: AppSpacing.h2),
                        Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.title(palette)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (bin != null && account != null) ...<Widget>[
            const AppDivider(),
            AppRow(
              label: l10n.confirmPayeeBank,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  WalletMark.bank(bin: bin),
                  SizedBox(width: AppSpacing.w8),
                  _PayeeValue(BankDirectory.byBin(bin)?.name ?? l10n.confirmUnknownBank(bin)),
                ],
              ),
            ),
            const AppDivider(),
            AppRow(label: l10n.confirmPayeeAccount, trailing: _PayeeValue(account, tabular: true)),
            const AppDivider(),
            AppRow(
              label: l10n.confirmPayeeHolder,
              trailing: _PayeeValue(holder ?? l10n.confirmPayeeNotInCode, muted: holder == null),
            ),
          ],
        ],
      ),
    );
  }
}

/// A payee value at the end of its row; long names wrap instead of pushing the label out.
class _PayeeValue extends StatelessWidget {
  const _PayeeValue(this.text, {this.tabular = false, this.muted = false});

  final String text;
  final bool tabular;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: AppTypography.bodyStrong(palette).copyWith(color: muted ? palette.muted : palette.ink, fontFeatures: tabular ? AppTypography.tabular : null),
      ),
    );
  }
}

/// The picked category as the grid shows it: its icon in its colour, on a wash of that colour, then its name.
class _CategoryValue extends StatelessWidget {
  const _CategoryValue({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color colour = palette.categoryColor(category.iconKey, tone: category.tone);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colour.withValues(alpha: AppPalette.washOpacity),
          borderRadius: BorderRadius.circular(AppSpacing.rPill),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w12, vertical: AppSpacing.h4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppIcon(AppIcons.forCategory(category.iconKey), size: AppIconSize.small, color: colour),
              SizedBox(width: AppSpacing.w4),
              Flexible(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong(palette).copyWith(color: palette.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the confirm screen for a scanned code ([qr]) or a saved fixed bill ([savedQrId]).
class QrConfirmRoute extends ConsumerWidget {
  const QrConfirmRoute({super.key, this.qr, this.savedQrId});

  final PaymentQr? qr;
  final String? savedQrId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final PaymentQr? scanned = qr;

    if (scanned != null) return QrConfirmScreen(qr: scanned);
    final SavedQr? bill = (ref.watch(savedQrsProvider).value ?? const <SavedQr>[]).where((SavedQr b) => b.id == savedQrId).firstOrNull;

    if (bill == null) return Scaffold(backgroundColor: palette.background);

    return QrConfirmScreen(qr: PaymentQrReader.read(bill.payload), bill: bill);
  }
}
