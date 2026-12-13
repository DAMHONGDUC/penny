import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode, DatePickerDateOrder;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/amount_input_formatter.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_bottom_actions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../../categories/presentation/category_grid.dart';
import '../../../categories/providers.dart';
import '../../domain/entities/transaction_record.dart';

/// One sheet per editable field of a transaction; each returns the new value, or null when cancelled.
abstract final class TransactionEditSheets {
  static Future<int?> amount(BuildContext context, int current) =>
      AppSheet(child: _AmountEditor(current: current)).show<int>(context);

  static Future<Category?> category(BuildContext context, TransactionRecord record) =>
      AppSheet(child: _CategoryEditor(record: record)).show<Category>(context);

  static Future<String?> wallet(BuildContext context, List<Wallet> wallets, String current) =>
      AppSheet(child: _WalletEditor(wallets: wallets, current: current)).show<String>(context);

  static Future<DateTime?> when(BuildContext context, DateTime current) =>
      AppSheet(child: _WhenEditor(current: current)).show<DateTime>(context);

  static Future<String?> note(BuildContext context, String current) =>
      AppSheet(child: _NoteEditor(current: current)).show<String>(context);
}

/// Title, the editor, then Cancel and Save pinned under it.
class _EditFrame extends StatelessWidget {
  const _EditFrame({required this.title, required this.child, required this.onSave});

  /// Share of the screen the sheet may take before its body scrolls.
  static const double maxHeightFactor = 0.85;

  final String title;
  final Widget child;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          Flexible(child: SingleChildScrollView(child: child)),
          AppBottomActions(
            inset: false,
            actions: <Widget>[
              AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
              AppButton(label: l10n.commonSave, onPressed: onSave),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountEditor extends StatefulWidget {
  const _AmountEditor({required this.current});

  final int current;

  @override
  State<_AmountEditor> createState() => _AmountEditorState();
}

class _AmountEditorState extends State<_AmountEditor> {
  late final TextEditingController _amount = TextEditingController(text: MoneyUtils.format(widget.current));

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = MoneyUtils.parse(_amount.text) ?? 0;

    return _EditFrame(
      title: l10n.editAmountTitle,
      onSave: amount == 0 ? null : () => Navigator.of(context).pop(amount),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              IntrinsicWidth(
                child: AppTextField(
                  controller: _amount,
                  autofocus: true,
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
          if (amount == 0) ...<Widget>[SizedBox(height: AppSpacing.h4), AppErrorLine(text: l10n.addAmountMissing)],
        ],
      ),
    );
  }
}

/// Expense or income on top, that kind's categories below; switching kind moves the transaction too.
class _CategoryEditor extends ConsumerStatefulWidget {
  const _CategoryEditor({required this.record});

  final TransactionRecord record;

  @override
  ConsumerState<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends ConsumerState<_CategoryEditor> {
  late CategoryKind _kind = widget.record.kind;
  Category? _picked;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = MonthUtils.keyOf(widget.record.occurredAt);
    final List<Category> categories = ref.watch(monthCategoriesProvider((monthKey, _kind))).value ?? const <Category>[];
    final String? selectedId = _picked?.id ?? (_kind == widget.record.kind ? widget.record.categoryId : null);
    final Category? chosen = _picked ?? categories.where((Category c) => c.id == selectedId).firstOrNull;

    return _EditFrame(
      title: l10n.editCategoryTitle,
      onSave: chosen == null ? null : () => Navigator.of(context).pop(chosen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSegmented<CategoryKind>(
            segments: <AppSegment<CategoryKind>>[
              AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
              AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
            ],
            selected: _kind,
            onChanged: (CategoryKind kind) => setState(() {
              _kind = kind;
              _picked = null;
            }),
          ),
          SizedBox(height: AppSpacing.h16),
          CategoryGrid(
            categories: categories,
            selectedId: selectedId,
            addLabel: l10n.addNewCategory,
            onSelected: (Category category) => setState(() => _picked = category),
            onAdd: () {
              // The router is looked up before the sheet closes and its context goes away.
              final GoRouter router = GoRouter.of(context);

              Navigator.of(context).pop();
              router.push('${AppRoutes.addCategory}?${AppRoutes.kindParam}=${_kind.name}');
            },
          ),
        ],
      ),
    );
  }
}

/// A single choice, so a tap applies it and closes the sheet; there is nothing to save.
class _WalletEditor extends StatelessWidget {
  const _WalletEditor({required this.wallets, required this.current});

  final List<Wallet> wallets;
  final String current;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * _EditFrame.maxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.editWalletTitle, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          Flexible(
            child: SingleChildScrollView(
              child: AppCard(
                child: Column(
                  children: <Widget>[
                    for (final (int index, Wallet wallet) in wallets.indexed) ...<Widget>[
                      if (index > 0) AppDivider(inset: AppSpacing.dividerIconInset),
                      // Its icon before the name, the way Settings lists its links; the whole row is the tap target.
                      Semantics(
                        selected: wallet.id == current,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(wallet.id),
                          child: Padding(
                            padding: EdgeInsets.only(left: AppSpacing.w16),
                            child: Row(
                              children: <Widget>[
                                AppIcon(AppIcons.forWallet(wallet.id), color: palette.primary),
                                Expanded(
                                  child: AppRow(
                                    label: wallet.name,
                                    emphasized: true,
                                    trailing: wallet.id == current ? AppIcon(AppIcons.check, color: palette.primary) : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhenEditor extends StatefulWidget {
  const _WhenEditor({required this.current});

  final DateTime current;

  @override
  State<_WhenEditor> createState() => _WhenEditorState();
}

class _WhenEditorState extends State<_WhenEditor> {
  late DateTime _value = widget.current;

  /// No future payments; the later of the two keeps a just-created time valid.
  late final DateTime _latest = widget.current.isAfter(DateTime.now()) ? widget.current : DateTime.now();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateFormat summary = DateFormat('EEEE, dd/MM/yyyy · HH:mm', Localizations.localeOf(context).languageCode);
    final DateTime latestDay = DateUtils.dateOnly(_latest);

    return _EditFrame(
      title: l10n.editWhenTitle,
      onSave: () => Navigator.of(context).pop(_value.isAfter(_latest) ? _latest : _value),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // The weekday follows the wheels; it is never picked.
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
            decoration: BoxDecoration(color: palette.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.r12)),
            child: Text(
              summary.format(_value.isAfter(_latest) ? _latest : _value),
              textAlign: TextAlign.center,
              style: AppTypography.bodyStrong(palette).copyWith(color: palette.primary),
            ),
          ),
          SizedBox(height: AppSpacing.h8),
          SizedBox(
            height: AppSpacing.wheelPicker,
            child: Row(
              children: <Widget>[
                Expanded(
                  flex: 7,
                  child: CupertinoDatePicker(
                    initialDateTime: DateUtils.dateOnly(widget.current),
                    maximumDate: latestDay,
                    mode: CupertinoDatePickerMode.date,
                    dateOrder: DatePickerDateOrder.dmy,
                    onDateTimeChanged: (DateTime day) =>
                        setState(() => _value = DateTime(day.year, day.month, day.day, _value.hour, _value.minute)),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: CupertinoDatePicker(
                    initialDateTime: widget.current,
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: true,
                    onDateTimeChanged: (DateTime time) =>
                        setState(() => _value = DateTime(_value.year, _value.month, _value.day, time.hour, time.minute)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({required this.current});

  final String current;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final TextEditingController _note = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return _EditFrame(
      title: l10n.editNoteTitle,
      onSave: () => Navigator.of(context).pop(_note.text.trim()),
      child: AppTextField(
        controller: _note,
        autofocus: true,
        hint: l10n.addNoteHint,
        textInputAction: TextInputAction.done,
        onSubmitted: (String text) => Navigator.of(context).pop(text.trim()),
      ),
    );
  }
}
