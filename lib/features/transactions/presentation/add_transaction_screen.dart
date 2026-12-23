import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/date_formats.dart';
import 'widgets/category_picker_card.dart';
import '../domain/category_suggest.dart';
import '../../wallets/domain/wallet_group.dart';
import '../../wallets/providers.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_form_errors.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/data/default_categories.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../domain/entities/transaction_place.dart';
import '../domain/entities/transaction_record.dart';
import '../../bills/providers.dart';
import '../../payment_methods/providers.dart';
import '../providers.dart';
import 'widgets/row_value.dart';
import 'widgets/transaction_cards.dart';
import 'widgets/transaction_edit_sheets.dart';
import 'widgets/place_picker.dart';
import 'widgets/platform_picker.dart';
import 'widgets/wallet_picker.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/widgets/app_amount_input.dart';

/// Add transaction (03) in three cards: title and description, the amount with its Chi / Thu switch,
/// then the category, source, date and photo rows.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.photo, this.amount, this.title, this.fromShortcut = false});

  /// The bill photo taken on the camera screen's bill mode; saved with the transaction.
  final Uint8List? photo;

  /// Filled in by a `penny://app/add` link, e.g. the Apple Pay shortcut: what was paid and where.
  final int? amount;

  /// The merchant of the link; it becomes the title.
  final String? title;

  /// Opened by the Apple Pay shortcut itself (not its test run): proof that it is set up.
  final bool fromShortcut;

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  int _amount = 0;
  String _title = '';
  String _note = '';
  CategoryKind _kind = CategoryKind.expense;
  Category? _category;
  String? _walletId;

  /// The app it was bought on (Shopee, Grab...); null for none.
  String? _platformId;

  /// Where it was spent; null for none.
  TransactionPlace? _place;
  DateTime _date = DateTime.now();
  bool _showErrors = false;
  final GlobalKey _amountAnchor = GlobalKey();
  final GlobalKey _categoryAnchor = GlobalKey();
  bool _saving = false;
  late Uint8List? _photo = widget.photo;

  /// Recent transactions, read once: they rank the category chips and suggest one for the title.
  List<TransactionRecord> _history = const <TransactionRecord>[];

  /// The category came from a past transaction with the same title, not from the user; the row says so.
  bool _suggested = false;

  /// The category is the kind's "Unknown" catch-all, put there until the user or a title hint picks one.
  bool _defaulted = false;

  /// The user chose the category themselves, so nothing replaces it.
  bool get _picked => _category != null && !_suggested && !_defaulted;

  @override
  void initState() {
    super.initState();
    final int? amount = widget.amount;
    final String title = widget.title?.trim() ?? '';

    if (amount != null && amount > 0) _amount = amount;
    if (title.isNotEmpty) _title = title;
    if (amount != null || title.isNotEmpty) {
      AppLogger.special(LogFlow.transactions, 'transaction/openAddFromLink', 'add screen opened from a link', <String, Object?>{'amount': amount, 'hasTitle': title.isNotEmpty});
    }
    if (widget.fromShortcut) unawaited(ref.read(applePayReadyProvider.notifier).markReady());
    unawaited(_suggest());
    unawaited(_loadHistory());
  }

  Future<void> _loadHistory() async {
    final DateTime now = DateTime.now();

    try {
      final List<TransactionRecord> history = await ref.read(transactionRepositoryProvider).listBetween(now.subtract(CategorySuggest.lookBack), now);

      if (!mounted) return;
      setState(() => _history = history);
      await _suggest();
    } catch (error, stackTrace) {
      // Only the hints are lost; the screen still works without them.
      AppLogger.error(LogFlow.transactions, 'category/loadHints', 'could not load the category suggestions', error, stackTrace);
    }
  }

  /// Picks the category last used for this title, else "Unknown", unless the user picked one.
  Future<void> _suggest() async {
    if (_picked) return;
    final (String title, String month, CategoryKind kind) = (_title, MonthUtils.keyOf(_date), _kind);
    final List<Category> categories = await ref.read(monthCategoriesProvider((month, kind)).future);
    final Category? hint = CategorySuggest.forTitle(_history, title, categories);
    final String unknownId = DefaultCategories.catchAllOf(kind);
    final Category? unknown = categories.where((Category c) => c.id == unknownId).firstOrNull;

    // The user may have picked or typed on while the list loaded.
    if (!mounted || (title, month, kind) != (_title, MonthUtils.keyOf(_date), _kind) || _picked) return;
    setState(() {
      _category = hint ?? unknown;
      _suggested = hint != null;
      _defaulted = hint == null && unknown != null;
    });
  }

  void _pick(Category picked) => setState(() {
    _kind = picked.kind;
    _category = picked;
    _suggested = false;
    _defaulted = false;
  });

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final String walletId = _walletId ?? WalletGroup.pickDefault(WalletGroup.offered(wallets), ref.watch(lastWalletProvider), orElse: ref.watch(defaultWalletProvider));
    final bool missingAmount = _amount == 0;
    final Category? category = _category;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.w16, AppSpacing.h12, AppSpacing.w16, 0),
              // Close at the start; snapping a bill or scanning a QR at the end, each taking this screen's place.
              child: Row(
                children: <Widget>[
                  AppRoundButton(icon: AppIcons.close, label: l10n.commonClose, onTap: () => context.pop()),
                  const Spacer(),
                  if (ref.watch(billPhotosProvider)) ...<Widget>[
                    AppRoundButton(
                      icon: AppIcons.camera,
                      label: l10n.homeQuickBill,
                      onTap: () => context.pushReplacement('${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}'),
                    ),
                    SizedBox(width: AppSpacing.w8),
                  ],
                  AppRoundButton(icon: AppIcons.qr, label: l10n.scanTitle, onTap: () => context.pushReplacement(AppRoutes.scan)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                scrollCacheExtent: AppFormErrors.formCache,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h16),
                children: <Widget>[
                  // The amount first on every screen, the title and description under it.
                  AppFormErrors.anchor(_amountAnchor),
                  TransactionAmountCard(
                    showEditIcon: false,
                    title: l10n.detailAmount,
                    amount: _amount,
                    kind: _kind,
                    amountKind: AmountKind.of(income: _kind == CategoryKind.income),
                    autofocus: widget.photo == null,
                    onChanged: (int amount) => setState(() => _amount = amount),
                    onKindChanged: (CategoryKind kind) {
                      setState(() {
                        _kind = kind;
                        _category = null;
                        _suggested = false;
                        _defaulted = false;
                      });
                      unawaited(_suggest());
                    },
                  ),
                  if (_showErrors && missingAmount) ...<Widget>[SizedBox(height: AppSpacing.h4), Center(child: AppErrorLine(text: l10n.addAmountMissing))],
                  SizedBox(height: AppSpacing.h12),
                  TransactionTextCard(
                    showEditIcon: false,
                    title: _title,
                    note: _note,
                    onChanged: (String title, String note) {
                      setState(() {
                        _title = title;
                        _note = note;
                      });
                      unawaited(_suggest());
                    },
                  ),
                  SizedBox(height: AppSpacing.h12),
                  // The category in a card of its own, above the other details.
                  AppFormErrors.anchor(_categoryAnchor),
                  CategoryPickerCard(kind: _kind, at: _date, selectedId: category?.id, suggested: _suggested, onSelected: _pick),
                  if (_showErrors && category == null) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addCategoryMissing)],
                  SizedBox(height: AppSpacing.h12),
                  TransactionInfoCard(
                    title: l10n.transactionInfoHeader,
                    rows: <Widget>[
                      WalletPicker(
                        label: l10n.addWallet,
                        wallets: wallets,
                        selectedId: walletId,
                        onChanged: (String id) => setState(() => _walletId = id),
                      ),
                      AppRow(label: l10n.detailPlatform, onTap: _pickPlatform, trailing: PlatformValue(platformId: _platformId)),
                      AppRow(label: l10n.detailPlace, onTap: _pickPlace, trailing: PlaceValue(place: _place)),
                      if (_photo != null)
                        AppRow(
                          label: l10n.billsTitle,
                          onTap: _takePhoto,
                          trailing: ClipRRect(
                            borderRadius: BorderRadius.circular(AppSpacing.r4),
                            child: Image.memory(_photo!, width: AppSpacing.rowIcon, height: AppSpacing.rowIcon, fit: BoxFit.cover),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.h12),
                  // The date and the time in a card of their own, each opening its own sheet, as on the detail screen.
                  TransactionInfoCard(
                    title: l10n.detailWhen,
                    rows: <Widget>[
                      AppRow(
                        label: l10n.addDate,
                        onTap: _pickDate,
                        trailing: RowValue(DateUtils.isSameDay(_date, DateTime.now()) ? l10n.addToday : AppDateFormats.day.format(_date)),
                      ),
                      AppRow(label: l10n.detailTime, onTap: _pickTime, trailing: RowValue(AppDateFormats.time.format(_date))),
                    ],
                  ),
                ],
              ),
            ),
            AppBottomActions(
              actions: <Widget>[AppButton(label: l10n.addSave, onPressed: _saving ? null : () => _save(walletId, category))],
            ),
          ],
        ),
      ),
    );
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
      AppLogger.error(LogFlow.bills, 'photo/take', 'could not take the bill photo', error, stackTrace, <String, Object?>{'from': 'add'});
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);

      return false;
    }
  }

  Future<void> _pickPlatform() async {
    final ({String? id})? picked = await PlatformSheet.show(context, _platformId);

    if (picked != null && mounted) setState(() => _platformId = picked.id);
  }

  Future<void> _pickPlace() async {
    final ({TransactionPlace? value})? picked = await PlaceSheet.show(context, _place);

    if (picked != null && mounted) setState(() => _place = picked.value);
  }

  /// The same date and time wheels as the transaction detail screen.
  Future<void> _pickDate() async {
    final DateTime? picked = await TransactionEditSheets.day(context, _date);

    if (picked != null && mounted) _setDate(picked);
  }

  Future<void> _pickTime() async {
    final DateTime? picked = await TransactionEditSheets.time(context, _date);

    if (picked != null && mounted) _setDate(picked);
  }

  void _setDate(DateTime picked) {
    final bool otherMonth = MonthUtils.keyOf(_date) != MonthUtils.keyOf(picked);

    // Another month has its own category list, so the earlier pick may not exist there.
    setState(() {
      _date = picked;
      if (otherMonth) {
        _category = null;
        _suggested = false;
        _defaulted = false;
      }
    });
    if (otherMonth) unawaited(_suggest());
  }

  Future<void> _save(String walletId, Category? category) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = _amount;

    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.transactions, <AppFormCheck>[
      (missing: amount == 0, key: _amountAnchor),
      (missing: category == null, key: _categoryAnchor),
    ])) {
      return;
    }
    if (category == null) return;
    setState(() => _saving = true);
    try {
      final String id = await ref
          .read(transactionRepositoryProvider)
          .add(
            TransactionDraft(
              kind: _kind,
              amount: amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              categoryTone: category.tone,
              walletId: walletId,
              note: _note.trim(),
              title: _title.trim(),
              occurredAt: _date,
              platformId: _platformId,
              place: _place,
            ),
          );
      final TransactionRecord? saved = _photo == null ? null : await ref.read(transactionRepositoryProvider).get(id);

      if (saved != null) await ref.read(transactionActionsProvider).attachPhoto(saved, _photo!, toAlbum: ref.read(billAlbumProvider));
      await AppMotion.success();
      // Wherever the add began, the Transactions tab takes over and brings the new row to its top.
      if (!mounted) return;
      ref.read(revealTransactionProvider.notifier).reveal(id, _date);
      context.go(AppRoutes.transactions);
    } catch (error) {
      // The repository logged it with the draft and its stack.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.addSaveFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}
