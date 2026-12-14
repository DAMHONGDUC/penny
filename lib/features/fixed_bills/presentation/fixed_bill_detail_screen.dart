import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_edit_highlight.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_wheel_picker_sheet.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/presentation/category_badge.dart';
import '../../categories/providers.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../../transactions/presentation/widgets/transaction_edit_sheets.dart';
import '../../wallets/presentation/wallet_chips.dart';
import '../domain/reminder_planner.dart';
import '../domain/saved_qr.dart';
import '../providers.dart';
import 'due_date_sheets.dart';
import 'fixed_bill_tile.dart';

/// One recurring income or expense: what it is, this period's amount, its details and, for an expense, who it pays.
/// Every field is edited in place, on this screen, and saved as soon as it changes; no sheet, no second screen.
/// "Đã chi" / "Đã thu" records this period.
class FixedBillDetailScreen extends ConsumerStatefulWidget {
  const FixedBillDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<FixedBillDetailScreen> createState() => _FixedBillDetailScreenState();
}

/// The one editor open under its row, if any.
enum _Open { none, wallet }

class _FixedBillDetailScreenState extends ConsumerState<FixedBillDetailScreen> {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  /// Reminder chips, in days before the due day.
  static const List<int> offsetChoices = <int>[3, 1, 0];

  final TextEditingController _name = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final TextEditingController _description = TextEditingController();
  final FocusNode _descriptionFocus = FocusNode();
  final TextEditingController _amount = TextEditingController();
  final FocusNode _amountFocus = FocusNode();
  final TextEditingController _perPeriod = TextEditingController();

  /// The bill the fields were filled from; a newer one fills them again, except what the user is typing.
  SavedQr? _filledFrom;
  _Open _open = _Open.none;
  Timer? _perPeriodSave;
  bool _showErrors = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus) unawaited(_saveName());
    });
    _descriptionFocus.addListener(() {
      if (!_descriptionFocus.hasFocus) unawaited(_saveDescription());
    });
  }

  @override
  void dispose() {
    _perPeriodSave?.cancel();
    _name.dispose();
    _nameFocus.dispose();
    _description.dispose();
    _descriptionFocus.dispose();
    _amount.dispose();
    _amountFocus.dispose();
    _perPeriod.dispose();
    super.dispose();
  }

  SavedQr? get _bill => (ref.read(savedQrsProvider).value ?? const <SavedQr>[]).where((SavedQr b) => b.id == widget.id).firstOrNull;

  void _fill(SavedQr bill) {
    final SavedQr? before = _filledFrom;

    if (identical(before, bill)) return;
    _filledFrom = bill;
    if (!_nameFocus.hasFocus) _name.text = bill.name;
    if (!_descriptionFocus.hasFocus) _description.text = bill.description;
    if (before == null || before.amount != bill.amount) _perPeriod.text = bill.amount == null ? '' : MoneyUtils.format(bill.amount!);
    // This period's amount starts at the saved one; kept as typed while the saved one stays the same.
    if (before != null && before.amount == bill.amount && before.amountMode == bill.amountMode) return;
    final int? amount = bill.amountMode == AmountMode.ask ? null : bill.amount;

    _amount.text = amount == null ? '' : MoneyUtils.format(amount);
  }

  void _toggle(_Open open) => setState(() => _open = _open == open ? _Open.none : open);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SavedQr? bill = (ref.watch(savedQrsProvider).value ?? const <SavedQr>[]).where((SavedQr b) => b.id == widget.id).firstOrNull;

    if (bill == null) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: AppHeaderBar(title: l10n.detailTitle),
      );
    }
    _fill(bill);
    final List<Category> categories = ref.watch(monthCategoriesProvider((MonthUtils.currentKey(), bill.kind))).value ?? const <Category>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Category? category = categories.where((Category c) => c.id == bill.categoryId).firstOrNull;
    final bool missingAmount = (MoneyUtils.parse(_amount.text) ?? 0) == 0;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.detailTitle),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(label: l10n.commonDelete, variant: AppButtonVariant.danger, icon: AppIcons.delete, onPressed: _saving ? null : () => _delete(bill)),
          AppButton(
            label: bill.isIncome ? l10n.fixedMarkReceived : l10n.fixedMarkSpent,
            icon: AppIcons.check,
            onPressed: _saving ? null : () => _record(bill, category, categories),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h32),
          children: <Widget>[
            _AmountCard(bill: bill, controller: _amount, focusNode: _amountFocus, onChanged: () => setState(() {})),
            if (_showErrors && missingAmount) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addAmountMissing)],
            SizedBox(height: AppSpacing.h12),
            _Summary(bill: bill, name: _name, nameFocus: _nameFocus, description: _description, descriptionFocus: _descriptionFocus),
            SizedBox(height: AppSpacing.h12),
            AppCardSection(
              title: l10n.transactionInfoHeader,
              child: Column(children: _infoRows(context, l10n, bill, category, categories, wallets)),
            ),
            if (_showErrors && category == null) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addCategoryMissing)],
            // Only an item with a due date has reminders; they get a card of their own, always shown in full.
            if (bill.hasDeadline) ...<Widget>[
              SizedBox(height: AppSpacing.h12),
              AppCardSection(
                title: l10n.fixedBillRemind,
                child: Column(children: _reminderRows(context, l10n, bill)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Card 3: each row shows its value; a tap opens its editor right under it, and a choice there is saved at once.
  List<Widget> _infoRows(BuildContext context, AppLocalizations l10n, SavedQr bill, Category? category, List<Category> categories, List<Wallet> wallets) {
    final AppPalette palette = context.palette;

    return <Widget>[
      // The category is the one field picked in a sheet: the grid of the month's categories does not fit under a row.
      _InfoRow(
        label: l10n.detailCategory,
        open: false,
        onTap: () => _pickCategory(bill),
        leading: category == null
            ? null
            : AppIcon(
                AppIcons.forCategory(category.iconKey),
                size: AppIconSize.small,
                color: palette.categoryColor(category.iconKey, tone: category.tone),
              ),
        value: '${bill.isIncome ? l10n.addIncome : l10n.addExpense} · ${category?.name ?? l10n.confirmPickCategory}',
        muted: category == null,
      ),
      const AppDivider(),
      _InfoRow(
        label: bill.isIncome ? l10n.fixedReceiveInto : l10n.detailWallet,
        open: _open == _Open.wallet,
        onTap: () => _toggle(_Open.wallet),
        leading: WalletMark(walletId: bill.walletId, size: AppSpacing.walletMarkRow),
        value: wallets.where((Wallet w) => w.id == bill.walletId).firstOrNull?.name ?? bill.walletId,
      ),
      if (_open == _Open.wallet)
        WalletChips(
          selectedId: bill.walletId,
          onChanged: (String id) => _save(bill.copyWith(walletId: id)),
        ),
      const AppDivider(),
      // Amount mode and repeat are picked in a sheet; the per-period amount is typed right on its row.
      _InfoRow(label: l10n.fixedAmountRow, open: false, onTap: () => _pickAmountMode(bill), value: _amountModeLabel(l10n, bill.amountMode)),
      if (bill.amountMode != AmountMode.ask) ...<Widget>[
        const AppDivider(),
        AppAmountRow(label: l10n.fixedBillPerPeriod, controller: _perPeriod, editable: true, onChanged: (String _) => _schedulePerPeriod()),
      ],
      const AppDivider(),
      _InfoRow(label: l10n.fixedRepeat, open: false, onTap: () => _pickRepeat(bill), value: _repeatLabel(l10n, bill.repeat)),
      if (bill.repeat != BillRepeat.none) ...<Widget>[
        const AppDivider(),
        // The due day or date is picked in a sheet on the date filter's calendar.
        _InfoRow(label: l10n.fixedDue, open: false, onTap: () => _pickDue(bill), value: _dueLabel(l10n, bill) ?? l10n.fixedBillPick, muted: !bill.hasDeadline),
      ],
    ];
  }

  /// The reminder card: one switch, then every option shown at once (days, time, overdue), never opened or closed.
  /// While the switch is off the options fade and keep their values.
  List<Widget> _reminderRows(BuildContext context, AppLocalizations l10n, SavedQr bill) {
    final AppPalette palette = context.palette;
