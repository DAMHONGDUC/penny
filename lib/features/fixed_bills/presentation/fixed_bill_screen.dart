import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../payment_methods/presentation/wallet_mark.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/platform/photo_library.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/id_utils.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_wheel_picker_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../../qr/domain/bank_directory.dart';
import '../../qr/domain/payment_qr.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../domain/saved_qr.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_chip_strip.dart';
import 'due_date_sheets.dart';
import 'qr_picture.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// Add (21) or edit (19) a recurring income or expense: an expense's QR, name, amount mode, category, wallet, deadline and reminders.
class FixedBillScreen extends ConsumerStatefulWidget {
  const FixedBillScreen({super.key, this.id, this.kind = CategoryKind.expense});

  final String? id;

  /// For a new one; an edited one keeps its own.
  final CategoryKind kind;

  @override
  ConsumerState<FixedBillScreen> createState() => _FixedBillScreenState();
}

class _FixedBillScreenState extends ConsumerState<FixedBillScreen> {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  /// Reminder chips, in days before the due day.
  static const List<int> offsetChoices = <int>[3, 1, 0];

  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  SavedQr? _original;
  late CategoryKind _kind = widget.kind;
  PaymentQr? _qr;
  AmountMode _mode = AmountMode.last;
  String? _categoryId;
  String? _walletId;
  BillRepeat _repeat = BillRepeat.monthly;
  int? _dueDay;
  DateTime? _dueDate;
  Set<int> _offsets = SavedQr.defaultOffsets.toSet();
  int _remindMinutes = SavedQr.defaultRemindMinutes;
  bool _remindOverdue = true;
  bool _remindOn = true;
  bool _loading = true;
  bool _saving = false;
  bool _showErrors = false;

  /// Set by the first change to a saved bill; Lưu shows only then, so an untouched bill reads as a display.
  bool _dirty = false;

  /// The wheel open under its row, if any.

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _change(VoidCallback fn) => setState(() {
    fn();
    _dirty = true;
  });

  Future<void> _pickDueDate() async {
    final DateTime? date = await DueDateSheet.show(context, initial: _dueDate);

    if (date == null || !mounted) return;
    _change(() => _dueDate = date);
  }

  Future<void> _pickDueDay() async {
    final int? day = await DueDaySheet.show(context, selected: _dueDay);

    if (day == null || !mounted) return;
    _change(() => _dueDay = day);
  }

  Future<void> _load() async {
    final String? id = widget.id;
    final SavedQr? bill = id == null ? null : await ref.read(savedQrRepositoryProvider).get(id);

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (bill == null) return;
      _original = bill;
      _kind = bill.kind;
      _qr = bill.payload.isEmpty ? null : PaymentQrReader.read(bill.payload);
      _name.text = bill.name;
      _description.text = bill.description;
      _amount.text = bill.amount == null ? '' : MoneyUtils.format(bill.amount!);
      _mode = bill.amountMode;
      _categoryId = bill.categoryId;
      _walletId = bill.walletId;
      _repeat = bill.repeat;
      _dueDay = bill.dueDay;
      _dueDate = bill.dueDate;
      _offsets = bill.remindOffsets.toSet();
      _remindMinutes = bill.remindMinutes;
      _remindOverdue = bill.remindOverdue;
      _remindOn = bill.remindOn;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Category> categories = ref.watch(monthCategoriesProvider((MonthUtils.currentKey(), _kind))).value ?? const <Category>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final String walletId = wallets.any((Wallet w) => w.id == _walletId) ? _walletId! : (wallets.isEmpty ? '' : wallets.first.id);
    final bool editing = _original != null;
    final bool income = _kind == CategoryKind.income;
    final Category? category = categories.where((Category c) => c.id == _categoryId).firstOrNull;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: editing ? l10n.fixedBillsTitle : (income ? l10n.fixedIncomeAdd : l10n.fixedBillAdd), close: true),
      body: _loading
          ? const SizedBox.shrink()
          : SafeArea(
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                      children: <Widget>[
                        // Money coming in has no code to pay.
                        if (!income) ...<Widget>[
                          _QrCard(qr: _qr, onScan: _scan, onSave: _saveQr, onRemove: () => _change(() => _qr = null)),
                          SizedBox(height: AppSpacing.h12),
                        ],
                        AppCard(
                          child: Column(
                            children: <Widget>[
                              AppRow(
                                label: l10n.fixedBillName,
                                trailing: SizedBox(
                                  width: AppSpacing.valueMaxWidth,
                                  child: AppTextField(
                                    controller: _name,
                                    plain: true,
                                    textAlign: TextAlign.end,
                                    hint: l10n.fixedBillNameHint,
                                    onChanged: (String _) => _change(() {}),
                                  ),
                                ),
                              ),
                              const AppDivider(),
                              AppRow(
                                label: l10n.fixedDescription,
                                trailing: SizedBox(
                                  width: AppSpacing.valueMaxWidth,
                                  child: AppTextField(
                                    controller: _description,
                                    plain: true,
                                    textAlign: TextAlign.end,
                                    hint: l10n.fixedDescriptionHint,
                                    onChanged: (String _) => _change(() {}),
                                  ),
                                ),
                              ),
                              const AppDivider(),
                              AppRow(
                                label: l10n.detailCategory,
                                trailing: Text(
                                  category?.name ?? l10n.fixedBillPick,
                                  style: AppTypography.bodyStrong(palette).copyWith(color: category == null ? palette.muted : palette.ink),
                                ),
                              ),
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
                                      onTap: () => _change(() => _categoryId = c.id),
                                    ),
                                  AppChoiceChip(
                                    label: l10n.addNewCategory,
                                    leading: AppIcon(AppIcons.add, size: AppIconSize.small, color: palette.muted),
                                    selected: false,
                                    onTap: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}'),
                                  ),
                                ],
                              ),
                              const AppDivider(),
                              AppRow(
                                label: income ? l10n.fixedReceiveInto : l10n.confirmPayFrom,
                                trailing: Text(wallets.where((Wallet w) => w.id == walletId).firstOrNull?.name ?? '', style: AppTypography.bodyStrong(palette)),
                              ),
                              ChipStrip(
                                children: <Widget>[
                                  for (final Wallet w in wallets)
                                    AppChoiceChip(
                                      label: w.name,
                                      leading: WalletMark(walletId: w.id, size: AppSpacing.walletMarkSmall),
                                      selected: w.id == walletId,
                                      onTap: () => _change(() => _walletId = w.id),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_showErrors && _name.text.trim().isEmpty) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.fixedBillNeedName)],
                        // Each setting is one card: its header above, its choice and the rows that follow from it inside.
                        SizedBox(height: AppSpacing.sectionGap),
                        AppSectionHeader(l10n.fixedBillAmountMode),
                        SizedBox(height: AppSpacing.h8),
                        AppCard(
                          child: Column(
                            children: <Widget>[
                              _CardSegment(
                                child: AppSegmented<AmountMode>(
                                  segments: <AppSegment<AmountMode>>[
                                    AppSegment<AmountMode>(AmountMode.fixed, l10n.amountFixed),
                                    AppSegment<AmountMode>(AmountMode.last, l10n.amountLast),
                                    AppSegment<AmountMode>(AmountMode.ask, l10n.amountAsk),
                                  ],
                                  selected: _mode,
                                  onChanged: (AmountMode mode) => _change(() => _mode = mode),
                                ),
                              ),
                              if (_mode != AmountMode.ask) ...<Widget>[
                                const AppDivider(),
                                AppAmountRow(label: l10n.fixedBillPerPeriod, controller: _amount, onChanged: (String _) => _change(() {})),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.sectionGap),
                        AppSectionHeader(income ? l10n.fixedIncomeDeadline : l10n.fixedBillDeadline),
                        SizedBox(height: AppSpacing.h8),
                        AppCard(
                          child: Column(
                            children: <Widget>[
                              _CardSegment(
                                child: AppSegmented<BillRepeat>(
                                  segments: <AppSegment<BillRepeat>>[
                                    AppSegment<BillRepeat>(BillRepeat.monthly, l10n.repeatMonthly),
                                    AppSegment<BillRepeat>(BillRepeat.quarterly, l10n.repeatQuarterly),
                                    AppSegment<BillRepeat>(BillRepeat.once, l10n.repeatOnce),
                                    AppSegment<BillRepeat>(BillRepeat.none, l10n.repeatNone),
                                  ],
                                  selected: _repeat,
                                  onChanged: (BillRepeat repeat) => _change(() => _repeat = repeat),
                                ),
                              ),
                              if (_repeat != BillRepeat.none) ...<Widget>[
                                const AppDivider(),
                                if (_repeat == BillRepeat.once) ...<Widget>[
                                  // The due date or day is picked in a sheet, the same as on the detail screen.
                                  AppRow(
                                    label: l10n.fixedBillDueDate,
                                    onTap: _pickDueDate,
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(_dueDate == null ? l10n.fixedBillPick : _dateFormat.format(_dueDate!), style: AppTypography.bodyStrong(palette)),
                                        SizedBox(width: AppSpacing.w4),
                                        AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                                      ],
                                    ),
                                  ),
                                ] else ...<Widget>[
                                  AppRow(
                                    label: l10n.fixedBillDueDay,
                                    onTap: _pickDueDay,
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(_dueDay == null ? l10n.fixedBillPick : l10n.fixedBillDueDayValue(_dueDay!), style: AppTypography.bodyStrong(palette)),
                                        SizedBox(width: AppSpacing.w4),
                                        AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                        if (_repeat != BillRepeat.none) ...<Widget>[
                          SizedBox(height: AppSpacing.sectionGap),
                          AppSectionHeader(l10n.fixedBillRemind),
                          SizedBox(height: AppSpacing.h8),
                          // One switch for all of this bill's reminders; while it is off the days, time and overdue option fade out and keep their values.
                          AppCard(
                            child: Column(
                              children: <Widget>[
                                AppRow(
                                  label: income ? l10n.fixedIncomeNotify : l10n.fixedBillNotify,
                                  emphasized: true,
                                  trailing: AppSwitch(
                                    value: _remindOn,
                                    semanticLabel: income ? l10n.fixedIncomeNotify : l10n.fixedBillNotify,
                                    onChanged: (bool on) => _change(() => _remindOn = on),
                                  ),
                                ),
                                const AppDivider(),
                                AppDimmed(
                                  enabled: _remindOn,
                                  child: Column(
                                    children: <Widget>[
                                      _CardSegment(
                                        child: Wrap(
                                          spacing: AppSpacing.w8,
                                          runSpacing: AppSpacing.h8,
                                          children: <Widget>[
                                            for (final int offset in offsetChoices)
                                              AppChoiceChip(
                                                label: switch (offset) {
                                                  0 => l10n.remindDueDay,
                                                  1 => l10n.remind1Day,
                                                  _ => l10n.remind3Days,
                                                },
                                                selected: _offsets.contains(offset),
                                                onTap: () => _change(() => _offsets.contains(offset) ? _offsets.remove(offset) : _offsets.add(offset)),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const AppDivider(),
                                      AppRow(
                                        label: l10n.fixedBillRemindAt,
                                        // The time is picked in a sheet, like every reminder time.
                                        onTap: _pickRemindTime,
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              MaterialLocalizations.of(context).formatTimeOfDay(_time, alwaysUse24HourFormat: true),
                                              style: AppTypography.bodyStrong(palette).copyWith(fontFeatures: AppTypography.tabular),
                                            ),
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
                                          value: _remindOverdue,
                                          semanticLabel: l10n.fixedBillOverdue,
                                          onChanged: (bool value) => _change(() => _remindOverdue = value),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (editing) ...<Widget>[
                          SizedBox(height: AppSpacing.h16),
                          Center(
                            child: TextButton(
                              onPressed: _delete,
                              child: Text(l10n.fixedBillDeleteLink, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!editing || _dirty)
                    AppBottomActions(
                      actions: <Widget>[
                        AppButton(label: editing ? l10n.commonSave : l10n.fixedBillSaveNew, onPressed: _saving ? null : () => _save(walletId, categories)),
                      ],
                    ),
                ],
              ),
            ),
    );
  }

  Future<void> _pickRemindTime() async {
    final TimeOfDay? picked = await AppWheelPickerSheet.time(context, title: AppLocalizations.of(context).fixedBillRemindAt, initial: _time);

    if (picked == null || !mounted) return;
    _change(() => _remindMinutes = picked.hour * Duration.minutesPerHour + picked.minute);
  }

  TimeOfDay get _time => TimeOfDay(hour: _remindMinutes ~/ Duration.minutesPerHour, minute: _remindMinutes % Duration.minutesPerHour);

  /// The code as a picture in Recents, for a bank app's "scan from photo"; add-only access is enough.
  Future<void> _saveQr() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PaymentQr? code = _qr;

    if (code == null || !await PermissionGuard.ensure(context, ref, AppPermission.photos)) return;
    try {
      final PhotoSaveResult result = await PhotoLibrary.save(await QrPicture.png(code.payload), album: false);
      final bool saved = result != PhotoSaveResult.denied;

      await (saved ? AppMotion.success() : AppMotion.failure());
      if (mounted) {
        AppNotice(message: saved ? l10n.fixedBillQrSaved : l10n.photosDenied, kind: saved ? AppNoticeKind.success : AppNoticeKind.error).show(context);
      }
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'qr picture failed', error, stackTrace);
      await AppMotion.failure();
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _scan() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PaymentQr? scanned = await context.push<PaymentQr>('${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.pickMode}');

    if (scanned == null || !mounted) return;
    if (scanned.isOneTime) {
      await AppMotion.failure();
      if (mounted) AppNotice(message: l10n.qrOneTime, kind: AppNoticeKind.error).show(context);

      return;
    }
    _change(() {
      _qr = scanned;
      if (_name.text.trim().isEmpty) _name.text = scanned.payeeName ?? BankDirectory.byBin(scanned.bankBin)?.name ?? '';
      _walletId ??= BankDirectory.byBin(scanned.bankBin)?.walletId;
    });
  }

  /// The month's categories in a sheet, the same picker as the QR confirm screen.
  Future<void> _pickCategory(List<Category> categories) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Category? picked = await AppSheet(
      child: Builder(
        builder: (BuildContext sheet) => CategoryGrid(
          categories: categories,
          selectedId: _categoryId,
          addLabel: l10n.addNewCategory,
          onSelected: (Category category) => Navigator.of(sheet).pop(category),
          onAdd: () {
            Navigator.of(sheet).pop();
            context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${CategoryKind.expense.name}');
          },
        ),
      ),
    ).show<Category>(context);

    if (picked != null && mounted) setState(() => _categoryId = picked.id);
  }

  Future<void> _pickDay() async {
    final int? day = await AppSheet(child: DueDaySheet(selected: _dueDay)).show<int>(context);

    if (day != null && mounted) setState(() => _dueDay = day);
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await AppWheelPickerSheet.date(
      context,
      title: AppLocalizations.of(context).fixedBillDueDate,
      initial: _dueDate ?? now,
      first: DateTime(now.year - 1),
      last: DateTime(now.year + 5),
    );

    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await AppWheelPickerSheet.time(context, title: AppLocalizations.of(context).fixedBillRemindAt, initial: _time);

    if (picked != null && mounted) setState(() => _remindMinutes = picked.hour * Duration.minutesPerHour + picked.minute);
  }

  Future<void> _save(String walletId, List<Category> categories) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PaymentQr? qr = _qr;
    final String name = _name.text.trim();
    final SavedQr? original = _original;

    if (qr == null || name.isEmpty) {
      setState(() => _showErrors = true);
      await AppMotion.failure();

      return;
    }
    final PaymentQr? before = original == null ? null : PaymentQrReader.read(original.payload);

    if (before != null && before.merchantKey != qr.merchantKey && !await _confirmAccountChange(before, qr)) return;
    final Category? category = categories.where((Category c) => c.id == _categoryId).firstOrNull;
    final DateTime now = DateTime.now();
    final SavedQr bill = SavedQr(
      id: original?.id ?? IdUtils.newId(),
      name: name,
      iconKey: category?.iconKey ?? original?.iconKey ?? 'bills',
      payload: qr.payload,
      payeeName: qr.payeeName ?? '',
      amountMode: _mode,
      amount: MoneyUtils.parse(_amount.text),
      categoryId: category?.id ?? original?.categoryId ?? 'bills',
      walletId: walletId,
      repeat: _repeat,
      dueDay: _repeat == BillRepeat.monthly || _repeat == BillRepeat.quarterly ? _dueDay : null,
      // Quarterly bills count their cycle from the month they were set up in.
      dueDate: _repeat == BillRepeat.once ? _dueDate : (_repeat == BillRepeat.quarterly ? original?.dueDate ?? DateTime(now.year, now.month) : null),
      remindOffsets: _offsets.toList()..sort((int a, int b) => b.compareTo(a)),
      remindMinutes: _remindMinutes,
      remindOverdue: _remindOverdue,
      remindOn: _remindOn,
      lastPaidPeriod: original?.lastPaidPeriod,
      useCount: original?.useCount ?? 0,
      createdAt: original?.createdAt ?? now,
    );

    setState(() => _saving = true);
    try {
      await ref.read(savedQrRepositoryProvider).save(bill);
      if (bill.hasDeadline && _remindOn && mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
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

  /// The new code pays someone else; each side named by its account number, else its payee.
  Future<bool> _confirmAccountChange(PaymentQr before, PaymentQr after) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    String label(PaymentQr code) => code.accountNumber ?? code.payeeName ?? l10n.confirmPayeeUnknown;

    return AppConfirmDialog(
      title: l10n.fixedBillAccountChangeTitle,
      body: l10n.fixedBillAccountChangeBody(label(before), label(after)),
      confirmLabel: l10n.fixedBillAccountChangeConfirm,
      cancelLabel: l10n.commonCancel,
    ).show(context);
  }

  Future<void> _delete() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SavedQr? original = _original;

    if (original == null) return;
    final bool confirmed = await AppConfirmDialog(
      title: l10n.fixedBillDeleteTitle,
      body: l10n.fixedBillDeleteBody,
      confirmLabel: l10n.commonDelete,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !mounted) return;
    try {
      await ref.read(savedQrRepositoryProvider).delete(original.id);
      await ref.read(billReminderServiceProvider).reschedule(l10n);
      if (mounted) context.pop();
    } catch (error) {
      // Logged with its stack by the repository.
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// The bill's code (19/21): a small QR, who it pays, and a way to scan again.
/// The choice at the top of a settings card (segments or chips), inset from the card's edge.
class _CardSegment extends StatelessWidget {
  const _CardSegment({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.all(AppSpacing.w12), child: SizedBox(width: double.infinity, child: child));
}

class _QrCard extends StatelessWidget {
  const _QrCard({required this.qr, required this.onScan, required this.onSave});

  final PaymentQr? qr;
  final VoidCallback onScan;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PaymentQr? code = qr;
    final String? bin = code?.bankBin;
    final String? bank = bin == null ? null : (BankDirectory.byBin(bin)?.name ?? bin);
    // In full: the owner checks it against the payee before paying, and it sits behind the app lock like the rest.
    final String? account = code?.accountNumber;

    return AppCard(
      radius: AppSpacing.r20,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w16),
        child: Row(
          children: <Widget>[
            Container(
              width: AppSpacing.qrPreview,
              height: AppSpacing.qrPreview,
              padding: EdgeInsets.all(AppSpacing.w4),
              decoration: BoxDecoration(color: AppPalette.qrPaper, borderRadius: BorderRadius.circular(AppSpacing.r12)),
              child: code == null
                  ? Center(child: AppIcon(AppIcons.qr, size: AppIconSize.large, color: palette.muted))
                  : QrImageView(data: code.payload, padding: EdgeInsets.zero, semanticsLabel: l10n.fixedBillQr),
            ),
            SizedBox(width: AppSpacing.w16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (code != null)
                    Row(
                      children: <Widget>[
                        AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.income),
                        SizedBox(width: AppSpacing.w4),
                        Text(l10n.fixedBillQrRead, style: AppTypography.captionStrong(palette).copyWith(color: palette.income)),
                      ],
                    ),
                  Text(
                    code == null ? l10n.fixedBillNoQr : (code.payeeName ?? bank ?? l10n.confirmPayeeUnknown),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong(palette),
                  ),
                  if (bank != null && account != null)
                    Row(
                      children: <Widget>[
                        WalletMark.bank(bin: bin!, size: AppSpacing.walletMarkSmall),
                        SizedBox(width: AppSpacing.w8),
                        Flexible(child: Text('$bank · $account', style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular))),
                      ],
                    ),
                  SizedBox(height: AppSpacing.h8),
                  // Both buttons span the column, so they are one size whatever their labels.
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: code == null ? l10n.fixedBillScan : l10n.fixedBillRescan,
                      variant: AppButtonVariant.secondary,
                      icon: AppIcons.qr,
                      onPressed: onScan,
                    ),
                  ),
                  if (code != null) ...<Widget>[
                    SizedBox(height: AppSpacing.h8),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(label: l10n.fixedBillSaveQr, variant: AppButtonVariant.secondary, icon: AppIcons.download, onPressed: onSave),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
