import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formats.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/id_utils.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_form_errors.dart';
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
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/presentation/category_badge.dart';
import '../../categories/providers.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/data/default_wallets.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../../transactions/presentation/widgets/category_picker_card.dart';
import '../../transactions/presentation/widgets/transaction_edit_sheets.dart';
import '../../wallets/domain/wallet_group.dart';
import '../../wallets/providers.dart';
import '../domain/reminder_planner.dart';
import '../domain/saved_qr.dart';
import '../providers.dart';
import 'due_date_sheets.dart';
import 'fixed_bill_tile.dart';

/// One recurring income or expense, every field edited in place and saved as soon as it changes.
/// Without an [id] it adds a new one of [kind]: the same cards, kept as a draft until Save.
class FixedBillDetailScreen extends ConsumerStatefulWidget {
  const FixedBillDetailScreen({super.key, this.id, this.kind = CategoryKind.expense});

  final String? id;
  final CategoryKind kind;

  @override
  ConsumerState<FixedBillDetailScreen> createState() => _FixedBillDetailScreenState();
}

class _FixedBillDetailScreenState extends ConsumerState<FixedBillDetailScreen> {

  /// Reminder chips, in days before the due day.
  static const List<int> offsetChoices = <int>[3, 1, 0];

  final TextEditingController _name = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final TextEditingController _description = TextEditingController();
  final FocusNode _descriptionFocus = FocusNode();
  final TextEditingController _amount = TextEditingController();
  final FocusNode _amountFocus = FocusNode();

  /// The bill the fields were filled from; a newer one fills them again, except what the user is typing.
  SavedQr? _filledFrom;

  /// The new item being added; null on a saved one's detail.
  late SavedQr? _draft = widget.id == null ? _newDraft() : null;
  Timer? _amountSave;
  bool _showErrors = false;
  final GlobalKey _amountAnchor = GlobalKey();
  final GlobalKey _nameAnchor = GlobalKey();
  final GlobalKey _categoryAnchor = GlobalKey();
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
    _amountSave?.cancel();
    _name.dispose();
    _nameFocus.dispose();
    _description.dispose();
    _descriptionFocus.dispose();
    _amount.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  SavedQr? get _bill => _draft ?? (ref.read(savedQrsProvider).value ?? const <SavedQr>[]).where((SavedQr b) => b.id == widget.id).firstOrNull;

  SavedQr _newDraft() => SavedQr(
    id: IdUtils.newId(),
    kind: widget.kind,
    name: '',
    iconKey: 'bills',
    payload: '',
    payeeName: '',
    amountMode: AmountMode.last,
    categoryId: '',
    walletId: ref.read(lastWalletProvider) ?? ref.read(defaultWalletProvider) ?? DefaultWallets.cashId,
    repeat: BillRepeat.monthly,
    createdAt: DateTime.now(),
  );

  /// A new item never starts on a source hidden since it was last picked; checked once the sources are loaded.
  void _keepOffered(List<Wallet> wallets) {
    final SavedQr? draft = _draft;
    final List<Wallet> offered = WalletGroup.offered(wallets);

    if (draft == null || offered.isEmpty || offered.any((Wallet w) => w.id == draft.walletId)) return;
    _draft = draft.copyWith(walletId: WalletGroup.pickDefault(offered, ref.read(defaultWalletProvider)));
  }

  void _fill(SavedQr bill) {
    final SavedQr? before = _filledFrom;

    if (identical(before, bill)) return;
    _filledFrom = bill;
    // A draft's name and description live only in their fields until it is added, so a draft change leaves them be.
    if (!_nameFocus.hasFocus && _draft == null) _name.text = bill.name;
    if (!_descriptionFocus.hasFocus && _draft == null) _description.text = bill.description;
    // This period's amount starts at the saved one; kept as typed while the saved one stays the same or is being typed.
    if (_amountFocus.hasFocus || (before != null && before.amount == bill.amount && before.amountMode == bill.amountMode)) return;
    final int? amount = bill.amountMode == AmountMode.ask ? null : bill.amount;

    _amount.text = amount == null ? '' : MoneyUtils.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];

    _keepOffered(wallets);
    final SavedQr? bill = _draft ?? (ref.watch(savedQrsProvider).value ?? const <SavedQr>[]).where((SavedQr b) => b.id == widget.id).firstOrNull;
    final bool adding = _draft != null;

    if (bill == null) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: AppHeaderBar(title: l10n.detailTitle),
      );
    }
    _fill(bill);
    final List<Category> categories = ref.watch(monthCategoriesProvider((MonthUtils.currentKey(), bill.kind))).value ?? const <Category>[];
    final Category? category = categories.where((Category c) => c.id == bill.categoryId).firstOrNull;
    final bool missingAmount = (MoneyUtils.parse(_amount.text) ?? 0) == 0;

    return Scaffold(
      backgroundColor: palette.background,
      // A saved item's Delete is the bar's own button.
      appBar: AppHeaderBar(
        title: adding ? (bill.isIncome ? l10n.fixedIncomeAdd : l10n.fixedBillAdd) : l10n.detailTitle,
        close: adding,
        actions: <Widget>[
          if (!adding)
            AppRoundButton(
              icon: AppIcons.delete,
              label: l10n.commonDelete,
              iconColor: palette.danger,
              onTap: () {
                if (!_saving) unawaited(_delete(bill));
              },
            ),
        ],
      ),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          if (adding)
            AppButton(label: l10n.commonSave, onPressed: _saving ? null : () => _add(bill, categories))
          else ...<Widget>[
            // Beside "Paid", the way back while the last payment is recent: this period, one paid ahead, or last month's.
            if (_undoable(bill))
              AppButton(
                label: l10n.fixedUndoPaid,
                icon: AppIcons.restore,
                variant: AppButtonVariant.secondary,
                onPressed: _saving ? null : () => _undo(bill),
              ),
            AppButton(
              label: bill.isIncome ? l10n.fixedMarkReceived : l10n.fixedMarkSpent,
              icon: AppIcons.check,
              onPressed: _saving ? null : () => _record(bill, category, categories),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: ListView(
          scrollCacheExtent: AppFormErrors.formCache,
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h32),
          children: <Widget>[
            AppFormErrors.anchor(_amountAnchor),
            _AmountCard(
              bill: bill,
              controller: _amount,
              focusNode: _amountFocus,
              autofocus: adding,
              onChanged: () {
                setState(() {});
                _scheduleAmountSave();
              },
            ),
            if (_showErrors && missingAmount && !adding) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addAmountMissing)],
            SizedBox(height: AppSpacing.h12),
            AppFormErrors.anchor(_nameAnchor),
            _Summary(bill: bill, draft: adding, name: _name, nameFocus: _nameFocus, description: _description, descriptionFocus: _descriptionFocus),
            // The name's error sits under its own card, so the scroll to it shows both.
            if (_showErrors && adding && _name.text.trim().isEmpty) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.fixedBillNeedName)],
            SizedBox(height: AppSpacing.h12),
            // The category in a card of its own; a tile saves the pick at once, the sheet can move the item to the other kind.
            AppFormErrors.anchor(_categoryAnchor),
            CategoryPickerCard(kind: bill.kind, at: DateTime.now(), selectedId: bill.categoryId, onSelected: (Category picked) => _pickCategory(bill, picked)),
            if (_showErrors && category == null) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addCategoryMissing)],
            SizedBox(height: AppSpacing.h12),
            AppCardSection(
              title: l10n.transactionInfoHeader,
              child: Column(children: _infoRows(context, l10n, bill, wallets)),
            ),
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
  List<Widget> _infoRows(BuildContext context, AppLocalizations l10n, SavedQr bill, List<Wallet> wallets) {
    return <Widget>[
      // The source is picked in a sheet, the same one the transaction detail uses.
      _InfoRow(
        label: bill.isIncome ? l10n.fixedReceiveInto : l10n.detailWallet,
        open: false,
        onTap: () => _pickWallet(bill, wallets),
        leading: WalletMark(walletId: bill.walletId, size: AppSpacing.walletMarkRow),
        value: wallets.where((Wallet w) => w.id == bill.walletId).firstOrNull?.name ?? bill.walletId,
      ),
      const AppDivider(),
      // Amount mode and repeat are picked in a sheet. The saved amount is only shown here: it is typed on the amount card.
      _InfoRow(label: l10n.fixedAmountRow, open: false, onTap: () => _pickAmountMode(bill), value: _amountModeLabel(l10n, bill.amountMode)),
      if (bill.amountMode != AmountMode.ask && _draft == null && bill.amount != null) ...<Widget>[
        const AppDivider(),
        AppRow(
          label: l10n.fixedBillPerPeriod,
          trailing: Text(
            '${MoneyUtils.format(bill.amount!)}${l10n.currencySuffix}',
            style: AppTypography.amount(context.palette).copyWith(color: context.palette.amountColor(income: bill.isIncome, fixedBill: true)),
          ),
        ),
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

    return <Widget>[
      AppRow(
        label: l10n.fixedRemind,
        emphasized: true,
        trailing: AppSwitch(value: bill.remindOn, semanticLabel: l10n.fixedRemind, onChanged: (bool on) => _setRemind(bill, on)),
      ),
      const AppDivider(),
      AppDimmed(
        enabled: bill.remindOn,
        child: Column(
          children: <Widget>[
            _Inset(
              child: Wrap(
                spacing: AppSpacing.w8,
                runSpacing: AppSpacing.h8,
                children: <Widget>[
                  for (final int offset in offsetChoices)
                    AppChoiceChip(
                      label: _offsetLabel(l10n, offset),
                      selected: bill.remindOffsets.contains(offset),
                      onTap: () => _save(bill.copyWith(remindOffsets: _toggled(bill.remindOffsets, offset))),
                    ),
                ],
              ),
            ),
            const AppDivider(),
            AppRow(
              label: l10n.fixedBillRemindAt,
              // The time is picked in a sheet, like every reminder time.
              onTap: () => _pickRemindTime(bill),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(_time(context, bill), style: AppTypography.bodyStrong(palette).copyWith(fontFeatures: AppTypography.tabular)),
                  SizedBox(width: AppSpacing.w4),
                  AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                ],
              ),
            ),
            const AppDivider(),
            AppRow(
              label: l10n.fixedBillOverdue,
              subtitle: l10n.fixedBillOverdueBody,
              trailing: AppSwitch(
                value: bill.remindOverdue,
                semanticLabel: l10n.fixedBillOverdue,
                onChanged: (bool on) => _save(bill.copyWith(remindOverdue: on)),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Future<void> _pickRemindTime(SavedQr bill) async {
    final TimeOfDay? picked = await AppWheelPickerSheet.time(
      context,
      title: AppLocalizations.of(context).fixedBillRemindAt,
      initial: TimeOfDay(hour: bill.remindMinutes ~/ Duration.minutesPerHour, minute: bill.remindMinutes % Duration.minutesPerHour),
    );

    if (picked == null || !mounted) return;
    await _save(bill.copyWith(remindMinutes: picked.hour * Duration.minutesPerHour + picked.minute));
  }

  static String _amountModeLabel(AppLocalizations l10n, AmountMode mode) => switch (mode) {
    AmountMode.fixed => l10n.amountFixed,
    AmountMode.last => l10n.amountLast,
    AmountMode.ask => l10n.amountAsk,
  };

  static String _repeatLabel(AppLocalizations l10n, BillRepeat repeat) => switch (repeat) {
    BillRepeat.monthly => l10n.repeatMonthly,
    BillRepeat.quarterly => l10n.repeatQuarterly,
    BillRepeat.once => l10n.repeatOnce,
    BillRepeat.none => l10n.repeatNone,
  };

  Future<void> _pickAmountMode(SavedQr bill) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AmountMode? mode = await AppOptionSheet<AmountMode>(
      title: l10n.fixedAmountRow,
      selected: bill.amountMode,
      options: <AppOption<AmountMode>>[for (final AmountMode m in AmountMode.values) AppOption<AmountMode>(m, _amountModeLabel(l10n, m))],
    ).show(context);

    if (mode == null || mode == bill.amountMode || !mounted) return;
    await _save(bill.copyWith(amountMode: mode));
  }

  Future<void> _pickRepeat(SavedQr bill) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BillRepeat? repeat = await AppOptionSheet<BillRepeat>(
      title: l10n.fixedRepeat,
      selected: bill.repeat,
      options: <AppOption<BillRepeat>>[
        for (final BillRepeat r in <BillRepeat>[BillRepeat.monthly, BillRepeat.quarterly, BillRepeat.once, BillRepeat.none])
          AppOption<BillRepeat>(r, _repeatLabel(l10n, r)),
      ],
    ).show(context);

    if (repeat == null || repeat == bill.repeat || !mounted) return;
    await _save(bill.withSchedule(repeat, dueDay: bill.dueDay, dueDate: bill.dueDate));
  }

  Future<void> _pickDue(SavedQr bill) async {
    if (bill.repeat == BillRepeat.once) {
      final DateTime? date = await DueDateSheet.show(context, initial: bill.dueDate);

      if (date == null || !mounted) return;
      await _save(bill.withSchedule(BillRepeat.once, dueDate: date));

      return;
    }
    final int? day = await DueDaySheet.show(context, selected: bill.dueDay);

    if (day == null || !mounted) return;
    await _save(bill.withSchedule(bill.repeat, dueDay: day, dueDate: bill.dueDate));
  }

  String? _dueLabel(AppLocalizations l10n, SavedQr bill) {
    if (!bill.hasDeadline) return null;

    return switch (bill.repeat) {
      BillRepeat.monthly => l10n.fixedDueMonthly(bill.dueDay!),
      BillRepeat.quarterly => l10n.fixedBillDueDayValue(bill.dueDay!),
      BillRepeat.once => AppDateFormats.day.format(bill.dueDate!),
      BillRepeat.none => null,
    };
  }

  static String _offsetLabel(AppLocalizations l10n, int offset) => switch (offset) {
    0 => l10n.remindDueDay,
    1 => l10n.remind1Day,
    _ => l10n.remind3Days,
  };

  static List<int> _toggled(List<int> offsets, int offset) =>
      (offsets.contains(offset) ? (<int>[...offsets]..remove(offset)) : <int>[...offsets, offset])..sort((int a, int b) => b.compareTo(a));

  static String _time(BuildContext context, SavedQr bill) => MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: bill.remindMinutes ~/ Duration.minutesPerHour, minute: bill.remindMinutes % Duration.minutesPerHour),
    alwaysUse24HourFormat: true,
  );

  /// Every edit lands here: saved, reminders planned again; a new item's draft only changes until Save.
  Future<void> _save(SavedQr updated) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (_draft != null) {
      setState(() => _draft = updated);

      return;
    }

    try {
      await ref.read(savedQrRepositoryProvider).save(updated);
      await ref.read(billReminderServiceProvider).reschedule(l10n);
    } catch (error) {
      // Logged with its stack by the repository.
      await AppMotion.failure();
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _setRemind(SavedQr bill, bool on) async {
    if (on && !await PermissionGuard.ensure(context, ref, AppPermission.notifications)) return;
    await _save(bill.copyWith(remindOn: on));
  }

  /// The name is saved when the field loses focus; an empty name goes back to the saved one.
  Future<void> _saveName() async {
    final SavedQr? bill = _bill;
    final String name = _name.text.trim();

    if (bill == null || _draft != null) return;
    if (name.isEmpty) {
      _name.text = bill.name;

      return;
    }
    if (name != bill.name) await _save(bill.copyWith(name: name));
  }

  /// The description is optional: an empty one is saved as empty.
  Future<void> _saveDescription() async {
    final SavedQr? bill = _bill;
    final String description = _description.text.trim();

    if (bill != null && _draft == null && description != bill.description) await _save(bill.copyWith(description: description));
  }

  /// The amount card is the one place the amount is typed: a saved item keeps it once the user pauses, not on every digit.
  /// An item asked each time has no amount to keep, so its card is only this period's figure.
  void _scheduleAmountSave() {
    _amountSave?.cancel();
    if (_draft != null) return;
    _amountSave = Timer(const Duration(milliseconds: 600), () {
      final SavedQr? bill = _bill;
      final int? amount = MoneyUtils.parse(_amount.text);

      if (bill == null || bill.amountMode == AmountMode.ask || amount == null || amount <= 0 || amount == bill.amount) return;
      unawaited(_save(bill.copyWith(amount: amount)));
    });
  }

  /// The source sheet of the transaction screens.
  Future<void> _pickWallet(SavedQr bill, List<Wallet> wallets) async {
    final String? picked = await TransactionEditSheets.wallet(context, wallets, bill.walletId);

    if (picked != null && picked != bill.walletId && mounted) await _save(bill.copyWith(walletId: picked));
  }

  /// A pick from the category card; one of the other kind moves the item to it.
  Future<void> _pickCategory(SavedQr bill, Category picked) async {
    if (picked.id == bill.categoryId && picked.kind == bill.kind) return;
    await _save(bill.copyWith(categoryId: picked.id, iconKey: picked.iconKey, kind: picked.kind));
  }

  /// Save on a new item: its name is needed; the first category of its kind stands in when none is picked.
  Future<void> _add(SavedQr draft, List<Category> categories) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = _name.text.trim();
    final Category? category = categories.where((Category c) => c.id == draft.categoryId).firstOrNull ?? categories.firstOrNull;

    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.fixedBills, <AppFormCheck>[
      (missing: name.isEmpty, key: _nameAnchor),
      (missing: category == null, key: _categoryAnchor),
    ])) {
      return;
    }
    if (category == null) return;
    final DateTime now = DateTime.now();
    final SavedQr bill = draft
        .copyWith(name: name, description: _description.text.trim(), amount: MoneyUtils.parse(_amount.text), categoryId: category.id, iconKey: category.iconKey)
        // Quarterly items count their cycle from the month they were set up in.
        .withSchedule(draft.repeat, dueDay: draft.dueDay, dueDate: draft.repeat == BillRepeat.quarterly ? DateTime(now.year, now.month) : draft.dueDate);

    setState(() => _saving = true);
    try {
      await ref.read(savedQrRepositoryProvider).save(bill);
      if (bill.hasDeadline && bill.remindOn && mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
      await ref.read(billReminderServiceProvider).reschedule(l10n);
      await AppMotion.success();
      if (!mounted) return;
      AppNotice(message: l10n.fixedBillSaved).show(context);
      context.pop();
    } catch (error) {
      // Logged with its stack by the repository.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _delete(SavedQr bill) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // No confirm dialog: the user asked for one tap to delete.
    try {
      await ref.read(savedQrRepositoryProvider).delete(bill.id);
      await ref.read(billReminderServiceProvider).reschedule(l10n);
      if (mounted) context.pop();
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  /// The last paid period is this month's, a later one, or last month's: older ones are history, not a slip to take back.
  static bool _undoable(SavedQr bill) {
    final String? paid = bill.lastPaidPeriod;

    return paid != null && paid.compareTo(MonthUtils.previous(MonthUtils.currentKey())) >= 0;
  }

  /// Undo: the last period's transaction goes and the item is unpaid again; the screen stays open.
  Future<void> _undo(SavedQr bill) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    setState(() => _saving = true);
    try {
      await ref.read(transactionActionsProvider).undoBillPaid(bill, l10n: l10n);
      await AppMotion.success();
      if (mounted) AppNotice(message: bill.isIncome ? l10n.fixedUndoneReceived : l10n.fixedUndonePaid).show(context);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'payment/undo', 'could not undo the payment', error, stackTrace, <String, Object?>{'id': bill.id, 'period': bill.lastPaidPeriod});
      await AppMotion.failure();
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// "Spent" / "Received": this period's transaction, recorded now, and the period closed.
  Future<void> _record(SavedQr bill, Category? category, List<Category> categories) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = MoneyUtils.parse(_amount.text) ?? 0;

    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.fixedBills, <AppFormCheck>[
      (missing: amount == 0, key: _amountAnchor),
      (missing: category == null, key: _categoryAnchor),
    ])) {
      return;
    }
    if (category == null) return;
    final TransactionDraft draft = TransactionDraft(
      kind: bill.kind,
      amount: amount,
      categoryId: category.id,
      categoryName: category.name,
      categoryIcon: category.iconKey,
      categoryRole: category.role,
      categoryTone: category.tone,
      walletId: bill.walletId,
      title: bill.name,
      note: bill.description,
      occurredAt: DateTime.now(),
      savedQrId: bill.id,
    );

    setState(() => _saving = true);
    try {
      await ref.read(transactionActionsProvider).payBillNow(draft, bill, categories: categories, l10n: l10n);
      await AppMotion.success();
      if (!mounted) return;
      AppNotice(message: bill.isIncome ? l10n.fixedMarkedReceived : l10n.fixedMarkedSpent, kind: AppNoticeKind.success).show(context);
      context.pop();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'payment/recordPeriod', 'could not record the payment of the period', error, stackTrace, <String, Object?>{'id': bill.id, 'kind': bill.kind.name});
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.addSaveFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// Card 2, under the amount: the item's name and, under it, its optional description, each typed in place behind a pencil; then where it stands this period.
class _Summary extends StatelessWidget {
  const _Summary({required this.bill, required this.draft, required this.name, required this.nameFocus, required this.description, required this.descriptionFocus});

  final SavedQr bill;

  /// A new item: it has no period yet, so only its kind is shown under the name.
  final bool draft;
  final TextEditingController name;
  final FocusNode nameFocus;
  final TextEditingController description;
  final FocusNode descriptionFocus;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    final bool paid = !draft && ReminderPlanner.paidThisPeriod(bill, now);
    final DateTime? due = draft ? null : ReminderPlanner.nextUnpaidDue(bill, now);
    final bool overdue = !paid && due != null && due.isBefore(DateTime(now.year, now.month, now.day));
    final String? status = draft ? null : FixedBillTile.status(l10n, bill, now);

    return AppCardSection(
      title: l10n.transactionTextHeader,
      child: Column(
        children: <Widget>[
          // Each typed line: the whole line starts the edit and tints while typed.
          AppEditHighlight(
            focusNode: nameFocus,
            controller: name,
            child: Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.w20, AppSpacing.h16, AppSpacing.w8, AppSpacing.h12),
              child: Row(
                children: <Widget>[
                  CategoryBadge(iconKey: bill.iconKey),
                  SizedBox(width: AppSpacing.w12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppTextField(
                          controller: name,
                          focusNode: nameFocus,
                          plain: true,
                          hint: l10n.fixedBillNameHint,
                          capitalize: true,
                          maxLines: 2,
                          minLines: 1,
                          style: AppTypography.title(palette),
                          textInputAction: TextInputAction.next,
                          onSubmitted: (String _) => descriptionFocus.requestFocus(),
                        ),
                        SizedBox(height: AppSpacing.h2),
                        Row(
                          children: <Widget>[
                            if (paid) ...<Widget>[AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.income), SizedBox(width: AppSpacing.w4)],
                            if (overdue) ...<Widget>[AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger), SizedBox(width: AppSpacing.w4)],
                            Flexible(
                              child: Text(
                                <String>[?status, if (bill.isIncome) l10n.addIncome else l10n.addExpense].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(palette).copyWith(color: overdue ? palette.danger : null),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _EditButton(label: l10n.fixedBillName, controller: name, focusNode: nameFocus),
                ],
              ),
            ),
          ),
          const AppDivider(),
          AppEditHighlight(
            focusNode: descriptionFocus,
            controller: description,
            child: Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.w20, AppSpacing.h4, AppSpacing.w8, AppSpacing.h4),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      controller: description,
                      focusNode: descriptionFocus,
                      plain: true,
                      hint: l10n.fixedDescriptionHint,
                      capitalize: true,
                      minLines: 1,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                    ),
                  ),
                  _EditButton(label: l10n.fixedDescription, controller: description, focusNode: descriptionFocus),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pencil beside a field typed in place: it says the field can be changed, and a tap puts the cursor at its end.
class _EditButton extends StatelessWidget {
  const _EditButton({required this.label, required this.controller, required this.focusNode});

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '${AppLocalizations.of(context).commonEdit} $label',
      onPressed: () {
        focusNode.requestFocus();
        controller.selection = TextSelection.collapsed(offset: controller.text.length);
      },
      icon: AppIcon(AppIcons.edit, size: AppIconSize.small, color: context.palette.muted),
    );
  }
}

/// Card 1, first on the screen: this period's amount, titled above the card and typed in place behind a pencil inside it; a tap anywhere on the card puts the cursor in it.
class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.bill, required this.controller, required this.focusNode, required this.onChanged, this.autofocus = false});

  final SavedQr bill;
  final bool autofocus;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppCardSection(
      title: l10n.detailAmount,
      // The amount input stands out: a stroke and a faint wash in its amount's colour.
      tone: AmountKind.of(income: bill.isIncome, fixed: true).color(context.palette),
      // The whole card starts the edit and tints while the amount is typed.
      child: AppEditHighlight(
        focusNode: focusNode,
        controller: controller,
        tone: AmountKind.of(income: bill.isIncome, fixed: true).color(context.palette),
        child: Stack(
          children: <Widget>[
            Padding(
              // Room on the right for the pencil in the corner.
              padding: EdgeInsets.fromLTRB(AppSpacing.w20, AppSpacing.h16, AppSpacing.w24 + AppSpacing.w16, AppSpacing.h16),
              child: AppAmountField(
                controller: controller,
                kind: AmountKind.of(income: bill.isIncome, fixed: true),
                focusNode: focusNode,
                autofocus: autofocus,
                textAlign: TextAlign.start,
                onChanged: (String _) => onChanged(),
              ),
            ),
            // The pencil says the amount can be typed; the whole card does the same on a tap.
            Positioned(top: AppSpacing.h16, right: AppSpacing.w16, child: const AppEditIcon()),
          ],
        ),
      ),
    );
  }
}

/// A picked field row: its value at the end, and a chevron that turns when its editor is open below (a pencil is only for typed fields).
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, required this.open, required this.onTap, this.leading, this.muted = false});

  final String label;
  final String value;
  final bool open;
  final VoidCallback onTap;
  final Widget? leading;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      expanded: open,
      child: AppRow(
        label: label,
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (leading case final Widget mark) ...<Widget>[mark, SizedBox(width: AppSpacing.w8)],
            _Value(value, muted: muted, highlighted: open),
            SizedBox(width: AppSpacing.w4),
            AnimatedRotation(
              turns: open ? 0.25 : 0,
              duration: const Duration(milliseconds: 150),
              child: AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// An editor's choice (segments, chips) inset from the card's edge.
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.w12),
      child: SizedBox(width: double.infinity, child: child),
    );
  }
}

/// A value at the end of its row; long text wraps instead of pushing the label out.
class _Value extends StatelessWidget {
  const _Value(this.text, {this.muted = false, this.highlighted = false});

  final String text;
  final bool muted;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
      child: Text(
        text,
        textAlign: TextAlign.end,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.bodyStrong(palette).copyWith(color: highlighted ? palette.primary : (muted ? palette.muted : palette.ink)),
      ),
    );
  }
}
