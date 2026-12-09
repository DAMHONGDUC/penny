import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/amount_input_formatter.dart';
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
import '../domain/entities/transaction_record.dart';
import '../providers.dart';

/// Add transaction (03): Chi / Thu, amount, a category from the month's grid, wallet, date, note.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  CategoryKind _kind = CategoryKind.expense;
  Category? _category;
  String? _walletId;
  DateTime _date = DateTime.now();
  bool _showErrors = false;
  bool _saving = false;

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

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(tooltip: l10n.commonClose, onPressed: () => context.pop(), icon: const AppIcon(AppIcons.close, size: AppIconSize.large)),
        title: Text(l10n.navAdd, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  AppSegmented<CategoryKind>(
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
                  SizedBox(height: AppSpacing.h24),
                  Text(l10n.addAmountLabel, style: AppTypography.overline(palette)),
                  SizedBox(height: AppSpacing.h8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: AppTextField(
                          controller: _amount,
                          autofocus: true,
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
                    selectedId: _category?.id,
                    addLabel: l10n.addNewCategory,
                    onSelected: (Category category) => setState(() => _category = category),
                    onAdd: () => context.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}'),
                  ),
                  if (_showErrors && _category == null) SizedBox(height: AppSpacing.h8),
                  if (_showErrors && _category == null) _ErrorLine(text: l10n.addCategoryMissing),
                  SizedBox(height: AppSpacing.h24),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppRow(
                          label: l10n.addWallet,
                          trailing: _WalletPicker(wallets: wallets, selectedId: walletId, onChanged: (String id) => setState(() => _walletId = id)),
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.addDate,
                          onTap: _pickDate,
                          trailing: Text(
                            DateUtils.isSameDay(_date, DateTime.now()) ? l10n.addToday : _dateFormat.format(_date),
                            style: AppTypography.bodyStrong(palette),
                          ),
                        ),
                        const AppDivider(),
                        Padding(
                          padding: EdgeInsets.all(AppSpacing.w12),
                          child: AppTextField(controller: _note, hint: '${l10n.addNote} · ${l10n.addNoteHint}', textInputAction: TextInputAction.done),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h16),
              child: SizedBox(width: double.infinity, child: AppButton(label: l10n.addSave, onPressed: _saving ? null : () => _save(walletId))),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(now.year - 5), lastDate: now);

    if (picked == null || !mounted) return;
    final bool otherMonth = MonthUtils.keyOf(_date) != MonthUtils.keyOf(picked);

    // Another month has its own category list, so the earlier pick may not exist there.
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day, now.hour, now.minute);
      if (otherMonth) _category = null;
    });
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
      await ref.read(transactionRepositoryProvider).add(
            TransactionDraft(
              kind: _kind,
              amount: amount,
              categoryId: category.id,
              categoryName: category.name,
              categoryIcon: category.iconKey,
              categoryRole: category.role,
              walletId: walletId,
              note: _note.text.trim(),
              occurredAt: _date,
            ),
          );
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

class _WalletPicker extends StatelessWidget {
  const _WalletPicker({required this.wallets, required this.selectedId, required this.onChanged});

  final List<Wallet> wallets;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Wallet? selected = wallets.where((Wallet wallet) => wallet.id == selectedId).firstOrNull;

    return PopupMenuButton<String>(
      initialValue: selectedId,
      onSelected: onChanged,
      color: palette.surface,
      itemBuilder: (BuildContext _) => <PopupMenuEntry<String>>[
        for (final Wallet wallet in wallets) PopupMenuItem<String>(value: wallet.id, child: Text(wallet.name, style: AppTypography.body(palette))),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(selected?.name ?? '', style: AppTypography.bodyStrong(palette)),
          AppIcon(AppIcons.chevron, color: palette.muted),
        ],
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      children: <Widget>[
        AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger),
        SizedBox(width: AppSpacing.w4),
        Text(text, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
      ],
    );
  }
}
