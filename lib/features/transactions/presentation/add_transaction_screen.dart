import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_bottom_actions.dart';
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
import '../domain/entities/transaction_record.dart';
import '../../bills/providers.dart';
import '../../payment_methods/providers.dart';
import '../providers.dart';
import 'widgets/row_value.dart';
import 'widgets/transaction_edit_sheets.dart';
import 'widgets/wallet_picker.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// Add transaction (03): Chi / Thu, amount, a category from the month's grid, wallet, date, note.
class AddTransactionScreen extends ConsumerStatefulWidget {
  /// Two rows of the grid; the rest open from its "Khác" tile.
  static const int visibleCategories = 10;

  const AddTransactionScreen({super.key, this.camera = false, this.amount, this.note, this.fromShortcut = false});

  /// Opened from "Chụp hoá đơn": the camera comes first and the photo is saved as the bill.
  final bool camera;

  /// Filled in by a `penny://app/add` link, e.g. the Apple Pay shortcut: what was paid and where.
  final int? amount;
  final String? note;

  /// Opened by the Apple Pay shortcut itself (not its test run): proof that it is set up.
  final bool fromShortcut;

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  CategoryKind _kind = CategoryKind.expense;
  Category? _category;
  String? _walletId;
  DateTime _date = DateTime.now();
  bool _showErrors = false;
  bool _saving = false;
  Uint8List? _photo;

  /// "Chụp hoá đơn" before the first photo: the form stays hidden behind the camera.
  late bool _waitingForCamera = widget.camera;

  @override
  void initState() {
    super.initState();
    final int? amount = widget.amount;
    final String note = widget.note?.trim() ?? '';

    if (amount != null && amount > 0) _amount.text = MoneyUtils.format(amount);
    if (note.isNotEmpty) _note.text = note;
    if (amount != null || note.isNotEmpty) AppLogger.info(LogFlow.transactions, 'add opened from a link', <String, Object?>{'amount': amount, 'hasNote': note.isNotEmpty});
    if (widget.fromShortcut) unawaited(ref.read(applePayReadyProvider.notifier).markReady());
    if (widget.camera) WidgetsBinding.instance.addPostFrameCallback((Duration _) => unawaited(_firstPhoto()));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = MonthUtils.keyOf(_date);
    final List<Category> categories = ref.watch(monthCategoriesProvider((monthKey, _kind))).value ?? const <Category>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final String walletId = _walletId ?? (wallets.isEmpty ? '' : wallets.first.id);
    final bool missingAmount = (MoneyUtils.parse(_amount.text) ?? 0) == 0;

    if (_waitingForCamera) return Scaffold(backgroundColor: palette.background);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.w16, AppSpacing.h12, AppSpacing.w16, 0),
              child: Row(
                children: <Widget>[
                  AppRoundButton(icon: AppIcons.close, label: l10n.commonClose, onTap: () => context.pop()),
                  Expanded(
                    child: Center(
                      child: AppSegmented<CategoryKind>(
                        shrinkWrap: true,
                        segments: <AppSegment<CategoryKind>>[
                          AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
                          AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
                        ],
                        selected: _kind,
                        onChanged: (CategoryKind kind) => setState(() {
                          _kind = kind;
                          _category = null;
                        }),
                      ),
                    ),
                  ),
                  // Keeps the segment centred against the close button.
                  SizedBox(width: AppSpacing.touchTarget),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h16),
                children: <Widget>[
                  Text(l10n.addAmountLabel, textAlign: TextAlign.center, style: AppTypography.overline(palette)),
                  SizedBox(height: AppSpacing.h8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      IntrinsicWidth(
                        child: AppTextField(
                          controller: _amount,
                          autofocus: !widget.camera,
                          plain: true,
                          textAlign: TextAlign.center,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                          style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular),
                          onChanged: (String _) => setState(() {}),
                        ),
                      ),
                      SizedBox(width: AppSpacing.w4),
                      Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: palette.muted)),
                    ],
                  ),
                  if (_showErrors && missingAmount) ...<Widget>[SizedBox(height: AppSpacing.h4), Center(child: AppErrorLine(text: l10n.addAmountMissing))],
                  SizedBox(height: AppSpacing.h24),
                  CategoryGrid(
                    categories: categories,
                    selectedId: _category?.id,
                    addLabel: l10n.addNewCategory,
                    visible: AddTransactionScreen.visibleCategories,
                    onSelected: (Category category) => setState(() => _category = category),
                    onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}'),
                  ),
                  if (_showErrors && _category == null) SizedBox(height: AppSpacing.h8),
                  if (_showErrors && _category == null) AppErrorLine(text: l10n.addCategoryMissing),
                  SizedBox(height: AppSpacing.h24),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.addWallet,
                          trailing: WalletPicker(wallets: wallets, selectedId: walletId, onChanged: (String id) => setState(() => _walletId = id)),
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.addDate,
                          onTap: _pickDate,
                          trailing: RowValue(
                            '${DateUtils.isSameDay(_date, DateTime.now()) ? l10n.addToday : _dateFormat.format(_date)} · ${_timeFormat.format(_date)}',
                          ),
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.addNote,
                          onTap: _pickNote,
                          trailing: RowValue(_note.text.isEmpty ? l10n.addNoteHint : _note.text, placeholder: _note.text.isEmpty),
                        ),
                        if (_photo != null) ...<Widget>[
                          const AppDivider(),
                          AppRow(
                            label: l10n.billsTitle,
                            onTap: _takePhoto,
                            trailing: ClipRRect(
                              borderRadius: BorderRadius.circular(AppSpacing.r4),
                              child: Image.memory(_photo!, width: AppSpacing.rowIcon, height: AppSpacing.rowIcon, fit: BoxFit.cover),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppBottomActions(actions: <Widget>[AppButton(label: l10n.addSave, onPressed: _saving ? null : () => _save(walletId))]),
          ],
        ),
      ),
    );
  }

  /// "Chụp hoá đơn": no photo taken (cancelled or failed) means no transaction, so the screen closes.
  Future<void> _firstPhoto() async {
    final bool taken = await _takePhoto();

    if (!mounted) return;
    if (!taken) {
      AppLogger.info(LogFlow.bills, 'bill capture cancelled');
      context.pop();

      return;
    }
    setState(() => _waitingForCamera = false);
  }

  /// True once a photo is kept.
  Future<bool> _takePhoto() async {
    if (!await PermissionGuard.ensure(context, ref, AppPermission.camera)) return false;
    try {
      final XFile? picked = await ImagePicker().pickImage(source: ImageSource.camera);

      if (picked == null || !mounted) return false;
      final Uint8List bytes = await picked.readAsBytes();

      if (mounted) setState(() => _photo = bytes);

      return true;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'bill photo not taken', error, stackTrace, <String, Object?>{'from': 'add'});
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);

      return false;
    }
  }

  /// The date-and-time sheet Chi tiết uses.
  Future<void> _pickDate() async {
    final DateTime? picked = await TransactionEditSheets.when(context, _date);

    if (picked == null || !mounted) return;
    final bool otherMonth = MonthUtils.keyOf(_date) != MonthUtils.keyOf(picked);

    // Another month has its own category list, so the earlier pick may not exist there.
    setState(() {
      _date = picked;
      if (otherMonth) _category = null;
    });
  }

  /// The note sheet Chi tiết uses.
  Future<void> _pickNote() async {
    final String? picked = await TransactionEditSheets.note(context, _note.text);

    if (picked == null || !mounted) return;
    setState(() => _note.text = picked.trim());
  }

  Future<void> _save(String walletId) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = MoneyUtils.parse(_amount.text) ?? 0;
    final Category? category = _category;

    if (amount == 0 || category == null) {
      setState(() => _showErrors = true);
      await AppMotion.failure();

      return;
    }
    setState(() => _saving = true);
    try {
      final String id = await ref.read(transactionRepositoryProvider).add(
            TransactionDraft(
              kind: _kind,
              amount: amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              categoryTone: category.tone,
              walletId: walletId,
              note: _note.text.trim(),
              occurredAt: _date,
            ),
          );
      final TransactionRecord? saved = _photo == null ? null : await ref.read(transactionRepositoryProvider).get(id);

      if (saved != null) await ref.read(transactionActionsProvider).attachPhoto(saved, _photo!, toAlbum: ref.read(billAlbumProvider));
      await AppMotion.success();
      if (mounted) context.pop();
    } catch (error) {
      // The repository logged it with the draft and its stack.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.addSaveFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}
