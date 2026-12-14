import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_amount_input.dart';
import '../../../../core/widgets/app_card_section.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_edit_highlight.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/enums/category_enums.dart';

/// Card 1 of a transaction: its title and the description under it, both typed right on the card.
/// [onChanged] follows every keystroke; [onCommit] runs when focus leaves a field, where Chi tiết saves.
class TransactionTextCard extends StatefulWidget {
  const TransactionTextCard({super.key, required this.title, required this.note, required this.onChanged, this.onCommit, this.showEditIcon = true});

  final String title;
  final String note;
  final void Function(String title, String note) onChanged;
  final void Function(String title, String note)? onCommit;

  /// The pencils on a saved transaction; a new one being created has nothing to edit yet, so it leaves them out.
  final bool showEditIcon;

  @override
  State<TransactionTextCard> createState() => _TransactionTextCardState();
}

class _TransactionTextCardState extends State<TransactionTextCard> {
  late final TextEditingController _title = TextEditingController(text: widget.title);
  late final TextEditingController _note = TextEditingController(text: widget.note);
  final FocusNode _titleFocus = FocusNode();
  final FocusNode _noteFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _titleFocus.addListener(_commitOnBlur);
    _noteFocus.addListener(_commitOnBlur);
  }

  @override
  void didUpdateWidget(TransactionTextCard old) {
    super.didUpdateWidget(old);
    // A saved edit comes back from the record; never overwrite what is being typed.
    if (!_titleFocus.hasFocus && _title.text != widget.title) _title.text = widget.title;
    if (!_noteFocus.hasFocus && _note.text != widget.note) _note.text = widget.note;
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _noteFocus.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _commitOnBlur() {
    if (_titleFocus.hasFocus || _noteFocus.hasFocus) return;
    widget.onCommit?.call(_title.text.trim(), _note.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppCardSection(
      title: l10n.transactionTextHeader,
      child: Column(
        children: <Widget>[
          _EditableLine(
            showEditIcon: widget.showEditIcon,
            focusNode: _titleFocus,
            controller: _title,
            child: AppTextField(
              controller: _title,
              focusNode: _titleFocus,
              plain: true,
              hint: l10n.transactionTitleHint,
              maxLines: 2,
              minLines: 1,
              textInputAction: TextInputAction.next,
              style: AppTypography.title(palette),
              onChanged: (String _) => widget.onChanged(_title.text, _note.text),
              onSubmitted: (String _) => _noteFocus.requestFocus(),
            ),
          ),
          const AppDivider(),
          _EditableLine(
            showEditIcon: widget.showEditIcon,
            focusNode: _noteFocus,
            controller: _note,
            child: AppTextField(
              controller: _note,
              focusNode: _noteFocus,
              plain: true,
              hint: l10n.transactionDescHint,
              minLines: 1,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              onChanged: (String _) => widget.onChanged(_title.text, _note.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// A field typed in place, with the pencil at its end inside the card. The whole line starts the edit and tints while typed.
class _EditableLine extends StatelessWidget {
  const _EditableLine({required this.focusNode, required this.controller, required this.child, required this.showEditIcon});

  final FocusNode focusNode;
  final TextEditingController controller;
  final Widget child;
  final bool showEditIcon;

  @override
  Widget build(BuildContext context) => AppEditHighlight(
    focusNode: focusNode,
    controller: controller,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
      child: Row(
        children: <Widget>[
          Expanded(child: child),
          if (showEditIcon) ...<Widget>[SizedBox(width: AppSpacing.w8), const AppEditIcon()],
        ],
      ),
    ),
  );
}

/// Card 2: the amount in display type, under [title]. Add shows the Chi / Thu switch above it ([onKindChanged]);
/// Chi tiết says the kind in [title], as it changes with the category.
class TransactionAmountCard extends StatefulWidget {
  const TransactionAmountCard({
    super.key,
    required this.title,
    required this.amount,
    required this.onChanged,
    this.onCommit,
    this.kind,
    this.onKindChanged,
    this.color,
    this.autofocus = false,
    this.showEditIcon = true,
  });

  /// Whole đồng; 0 is an empty field.
  final String title;
  final int amount;
  final ValueChanged<int> onChanged;

  /// Focus left the field with a real amount (above 0).
  final ValueChanged<int>? onCommit;
  final CategoryKind? kind;
  final ValueChanged<CategoryKind>? onKindChanged;
  final Color? color;
  final bool autofocus;

  /// The corner pencil on a saved amount; left out while creating.
  final bool showEditIcon;

  @override
  State<TransactionAmountCard> createState() => _TransactionAmountCardState();
}

class _TransactionAmountCardState extends State<TransactionAmountCard> {
  late final TextEditingController _controller = TextEditingController(text: _format(widget.amount));
  final FocusNode _amountFocus = FocusNode();
  bool _focused = false;

  static String _format(int amount) => amount == 0 ? '' : MoneyUtils.format(amount);

  @override
  void didUpdateWidget(TransactionAmountCard old) {
    super.didUpdateWidget(old);
    if (!_focused && (MoneyUtils.parse(_controller.text) ?? 0) != widget.amount) _controller.text = _format(widget.amount);
  }

  @override
  void dispose() {
    _amountFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _focusChanged(bool focused) {
    _focused = focused;
    if (focused) return;
    final int typed = MoneyUtils.parse(_controller.text) ?? 0;

    // An emptied field goes back to the amount it had; zero is never saved.
    if (typed == 0) {
      _controller.text = _format(widget.amount);
    } else {
      widget.onCommit?.call(typed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final CategoryKind? kind = widget.kind;
    final ValueChanged<CategoryKind>? onKindChanged = widget.onKindChanged;
    return AppCardSection(
      title: widget.title,
      // The whole card starts the edit and tints while the amount is typed.
      child: AppEditHighlight(
        focusNode: _amountFocus,
        controller: _controller,
        child: Stack(
          children: <Widget>[
            Padding(
              // The same room on both sides, so the figure stays centred and clear of the pencil in the corner.
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16 + AppSpacing.w16, vertical: AppSpacing.h12),
              child: Column(
                children: <Widget>[
                  if (kind != null && onKindChanged != null) ...<Widget>[
                    SizedBox(
                      width: AppSpacing.kindSwitch,
                      child: AppSegmented<CategoryKind>(
                        segments: <AppSegment<CategoryKind>>[
                          AppSegment<CategoryKind>(CategoryKind.expense, AppLocalizations.of(context).addExpense),
                          AppSegment<CategoryKind>(CategoryKind.income, AppLocalizations.of(context).addIncome),
                        ],
                        selected: kind,
                        onChanged: onKindChanged,
                      ),
                    ),
                    SizedBox(height: AppSpacing.h8),
                  ],
                  Focus(
                    canRequestFocus: false,
                    onFocusChange: _focusChanged,
                    child: AppAmountInput(
                      controller: _controller,
                      focusNode: _amountFocus,
                      autofocus: widget.autofocus,
                      color: widget.color,
                      onChanged: (String text) => widget.onChanged(MoneyUtils.parse(text) ?? 0),
                    ),
                  ),
                ],
              ),
            ),
            // An amount card keeps its pencil in the top-right corner.
            if (widget.showEditIcon) Positioned(top: AppSpacing.h12, right: AppSpacing.w12, child: const AppEditIcon()),
          ],
        ),
      ),
    );
  }
}

/// Card 3: the rows that say where it belongs (category, source, time...), each opening its own sheet.
class TransactionInfoCard extends StatelessWidget {
  const TransactionInfoCard({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => AppCardSection(
    title: title,
    child: Column(
      children: <Widget>[
        for (final (int index, Widget row) in rows.indexed) ...<Widget>[if (index > 0) const AppDivider(), row],
      ],
    ),
  );
}
