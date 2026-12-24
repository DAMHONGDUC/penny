import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/date_formats.dart';
import 'widgets/category_picker_card.dart';
import '../data/category_advisor.dart';
import '../data/place_tagger.dart';
import '../domain/entities/add_prefill.dart';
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
import '../../bill_scan/providers.dart';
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
  const AddTransactionScreen({super.key, this.photo, this.amount, this.title, this.fromShortcut = false, this.prefill});

  /// The bill photo taken on the camera screen's bill mode; saved with the transaction.
  final Uint8List? photo;

  /// Filled in by a `penny://app/add` link, e.g. the Apple Pay shortcut: what was paid and where.
  final int? amount;

  /// The merchant of the link; it becomes the title.
  final String? title;

  /// Opened by the Apple Pay shortcut itself (not its test run): proof that it is set up.
  final bool fromShortcut;

  /// Read by the app from a sentence or a bill; each field it filled is tagged until the user changes it.
  final AddPrefill? prefill;

  /// How long the title rests before Gemini is asked about it.
  static const Duration askDelay = Duration(seconds: 1);

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  int _amount = 0;
  String _title = '';
  String _note = '';
  late CategoryKind _kind = widget.prefill?.kind ?? CategoryKind.expense;
  Category? _category;
  String? _walletId;

  /// The app it was bought on (Shopee, Grab...); null for none.
  String? _platformId;

  /// Where it was spent; null for none. Filled in from the phone until the user sets or clears it.
  TransactionPlace? _place;
  bool _placeSet = false;

  /// The reading begun when the screen opened; a save that comes first leaves it to finish on its own.
  Future<TransactionPlace?>? _here;
  late DateTime _date = widget.prefill?.at ?? DateTime.now();
  bool _showErrors = false;
  final GlobalKey _amountAnchor = GlobalKey();
  final GlobalKey _categoryAnchor = GlobalKey();
  bool _saving = false;
  late Uint8List? _photo = widget.photo;

  /// Recent transactions, read once: they suggest a category for the title.
  List<TransactionRecord> _history = const <TransactionRecord>[];

  /// The category came from a past transaction with the same title, not from the user; the row says so.
  bool _suggested = false;

  /// The category is the kind's "Unknown" catch-all, put there until the user or a title hint picks one.
  bool _defaulted = false;

  /// What the app filled in and the user has not touched yet.
  late bool _amountFilled = widget.prefill?.amount != null;
  late bool _textFilled = <String?>[widget.prefill?.title, widget.prefill?.note].any((String? text) => text != null && text.isNotEmpty);
  late bool _dateFilled = widget.prefill?.at != null;

  /// Runs once the title has been still for [askDelay]; every keystroke starts it over.
  Timer? _ask;

  /// The user chose the category themselves, so nothing replaces it.
  bool get _picked => _category != null && !_suggested && !_defaulted;

  @override
  void initState() {
    super.initState();
    final int? amount = widget.amount;
    final String title = widget.title?.trim() ?? '';

    if (amount != null && amount > 0) _amount = amount;
    if (title.isNotEmpty) _title = title;
    if (widget.prefill case final AddPrefill prefill) {
      _amount = prefill.amount ?? 0;
      _title = prefill.title;
      _note = prefill.note;
      _walletId = prefill.walletId;
      if (prefill.categoryHold == PrefillCategory.picked) _category = prefill.category;
    }
    if (amount != null || title.isNotEmpty) {
      AppLogger.special(LogFlow.transactions, 'transaction/openAddFromLink', 'add screen opened from a link', <String, Object?>{'amount': amount, 'hasTitle': title.isNotEmpty});
    }
    if (widget.fromShortcut) unawaited(ref.read(applePayReadyProvider.notifier).markReady());
    unawaited(_suggest());
    unawaited(_loadHistory());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_here == null) unawaited(_locate(_here = ref.read(placeTaggerProvider).here(language: AppLocalizations.of(context).localeName)));
  }

  Future<void> _locate(Future<TransactionPlace?> reading) async {
    final TransactionPlace? here = await reading;

    if (mounted && !_saving && !_placeSet && here != null && PlaceTagger.fits(_date)) setState(() => _place = here);
  }

  @override
  void dispose() {
    _ask?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final List<TransactionRecord> history = await ref.read(categoryAdvisorProvider).history();

    if (!mounted) return;
    setState(() => _history = history);
    await _suggest();
  }

  /// Picks the category the title most likely belongs to, else "Unknown", unless the user picked one.
  Future<void> _suggest() async {
    _ask?.cancel();
    if (_picked) return;
    final (String title, String month, CategoryKind kind) = (_title, MonthUtils.keyOf(_date), _kind);
    final List<Category> categories = await ref.read(monthCategoriesProvider((month, kind)).future);

    if (!_stillAbout(title, month, kind)) return;
    final CategoryAdvisor advisor = ref.read(categoryAdvisorProvider);
    final Category? given = _given(categories);

    // "Unknown" as given stays as it was: it is the catch-all, not a suggestion.
    if (given != null && widget.prefill?.categoryHold == PrefillCategory.shown) return _show(_isCatchAll(given) ? null : given, categories);
    final Category? hint = advisor.onPhone(title, history: _history, categories: categories, at: _date, amount: _amount) ?? (given == null || _isCatchAll(given) ? null : given);

    _show(hint, categories);
    if (hint != null || !advisor.canAsk(title)) return;
    // Known answers come at once; a new title is asked about only once the typing stops.
    if (advisor.knows(title, categories)) {
      await _askGemini(title, month, kind, categories);
    } else {
      _ask = Timer(AddTransactionScreen.askDelay, () => unawaited(_askGemini(title, month, kind, categories)));
    }
  }

  Future<void> _askGemini(String title, String month, CategoryKind kind, List<Category> categories) async {
    final Category? picked = await ref.read(categoryAdvisorProvider).ask(title, categories);

    if (picked != null && _stillAbout(title, month, kind)) _show(picked, categories);
  }

  /// False once the user has picked a category or typed on while an answer was on its way.
  bool _stillAbout(String title, String month, CategoryKind kind) => mounted && !_picked && (title, month, kind) == (_title, MonthUtils.keyOf(_date), _kind);

  /// The category that came with the title, while the title is still the one it came with.
  Category? _given(List<Category> categories) {
    final AddPrefill? prefill = widget.prefill;

    return prefill == null || prefill.title != _title ? null : categories.where((Category c) => c.id == prefill.category?.id).firstOrNull;
  }

  bool _isCatchAll(Category category) => DefaultCategories.catchAllIds.contains(category.id);

  void _show(Category? hint, List<Category> categories) {
    final Category? unknown = categories.where((Category c) => c.id == DefaultCategories.catchAllOf(_kind)).firstOrNull;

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
                  if (ref.watch(billModeProvider)) ...<Widget>[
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
                    suggested: _amountFilled,
                    // A bill or sentence with no amount puts the cursor there; one already read keeps the form in view.
                    autofocus: widget.photo == null && widget.prefill?.amount == null,
                    onChanged: (int amount) => setState(() {
                      _amount = amount;
                      _amountFilled = false;
                    }),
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
                    suggested: _textFilled,
                    onChanged: (String title, String note) {
                      setState(() {
                        _title = title;
                        _note = note;
                        _textFilled = false;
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
                    suggested: _dateFilled,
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

    if (picked == null || !mounted) return;
    setState(() {
      _place = picked.value;
      _placeSet = true;
    });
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
      _dateFilled = false;
      // Where the phone is now says nothing about another day.
      if (!_placeSet && !PlaceTagger.fits(picked)) _place = null;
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
      if (_place == null && !_placeSet) unawaited(ref.read(placeTaggerProvider).tag(id, _date, language: l10n.localeName, found: _here));
      final TransactionRecord? saved = _photo == null ? null : await ref.read(transactionRepositoryProvider).get(id);

      if (saved != null) await ref.read(transactionActionsProvider).attachPhoto(saved, _photo!, toAlbum: ref.read(billAlbumProvider));
      await AppMotion.success();
      // Wherever the add began, the Transactions tab takes over and brings the new row to its top.
      if (!mounted) return;
      if (widget.prefill?.returns ?? false) {
        context.pop(id);

        return;
      }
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
