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
import '../../../../core/widgets/app_tag_pill.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/enums/category_enums.dart';

/// Card 1 of a transaction: its title and the description under it, both typed right on the card.
/// [onChanged] follows every keystroke; [onCommit] runs when focus leaves a field, where the detail screen saves.
class TransactionTextCard extends StatefulWidget {
  const TransactionTextCard({super.key, required this.title, required this.note, required this.onChanged, this.onCommit, this.showEditIcon = true, this.showNote = true, this.suggested = false});

  final String title;
  final String note;
  final void Function(String title, String note) onChanged;
  final void Function(String title, String note)? onCommit;

  /// The pencils on a saved transaction; a new one being created has nothing to edit yet, so it leaves them out.
  final bool showEditIcon;

  /// Off, the card holds the title alone, as on the quick note's sheet.
  final bool showNote;

  /// The app filled it in and the user has not changed it: the title says so.
  final bool suggested;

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
      title: widget.showNote ? l10n.transactionTextHeader : l10n.transactionTitleHint,
      info: widget.suggested ? const _SuggestedTag() : null,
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
              capitalize: true,
              maxLines: 2,
              minLines: 1,
              textInputAction: widget.showNote ? TextInputAction.next : TextInputAction.done,
              style: AppTypography.title(palette),
              onChanged: (String _) => widget.onChanged(_title.text, _note.text),
              onSubmitted: (String _) => widget.showNote ? _noteFocus.requestFocus() : _titleFocus.unfocus(),
            ),
          ),
          if (widget.showNote) ...<Widget>[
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
                capitalize: true,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                onChanged: (String _) => widget.onChanged(_title.text, _note.text),
              ),
            ),
          ],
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
  Widget build(BuildContext context) {
    return AppEditHighlight(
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
}

/// Card 2: the amount in display type, under [title]. Add shows the Chi / Thu switch above it ([onKindChanged]);
/// The detail screen says the kind in [title], as it changes with the category.
class TransactionAmountCard extends StatefulWidget {
  const TransactionAmountCard({
    super.key,
    required this.title,
    required this.amount,
    required this.onChanged,
    this.onCommit,
    this.kind,
    this.onKindChanged,
    required this.amountKind,
    this.autofocus = false,
    this.showEditIcon = true,
    this.suggested = false,
    this.suggestions = const <int>[],
    this.onSuggestion,
  });

  /// Whole dong; 0 is an empty field.
  final String title;
  final int amount;
  final ValueChanged<int> onChanged;

  /// Focus left the field with a real amount (above 0).
  final ValueChanged<int>? onCommit;
  final CategoryKind? kind;
  final ValueChanged<CategoryKind>? onKindChanged;

  /// Sets the figure's sign and colour.
  final AmountKind amountKind;
  final bool autofocus;

  /// The corner pencil on a saved amount; left out while creating.
  final bool showEditIcon;

  /// As on [TransactionTextCard].
  final bool suggested;

  /// Ready amounts as short chips under the figure ("300k", "1 tr"), such as the daily budget's; the one equal to
  /// [amount] is marked. A tap fills the figure and calls [onSuggestion].
  final List<int> suggestions;
  final ValueChanged<int>? onSuggestion;

  @override
  State<TransactionAmountCard> createState() => _TransactionAmountCardState();
}

class _TransactionAmountCardState extends State<TransactionAmountCard> {
  late final TextEditingController _controller = TextEditingController(text: _format(widget.amount));
  final FocusNode _amountFocus = FocusNode();
  bool _focused = false;

  /// A chip just filled the figure: leaving the field then is not a typed commit, the chip already said it.
  int? _picked;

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
    final int? picked = _picked;

    _picked = null;
    if (picked != null && picked == typed) return;
    // An emptied field goes back to the amount it had; zero is never saved.
    if (typed == 0) {
      _controller.text = _format(widget.amount);
    } else {
      widget.onCommit?.call(typed);
    }
  }

  /// A chip fills the figure as if typed and closes the keyboard.
  void _pick(int amount) {
    _picked = amount;
    _controller.text = _format(amount);
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onSuggestion?.call(amount);
  }

  /// "300k", "1 tr": short, so the chips stay on one line.
  static String _short(AppLocalizations l10n, int amount) =>
      amount >= _million && amount % _million == 0 ? l10n.amountShortMillion(amount ~/ _million) : l10n.amountShortThousand(amount ~/ _thousand);

  static const int _thousand = 1000;
  static const int _million = 1000000;

  @override
  Widget build(BuildContext context) {
    final CategoryKind? kind = widget.kind;
    final ValueChanged<CategoryKind>? onKindChanged = widget.onKindChanged;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget section = AppCardSection(
      title: widget.title,
      info: widget.suggested ? const _SuggestedTag() : null,
      // The amount input stands out: a stroke and a faint wash in its amount's colour; a plain figure takes the brand's.
      tone: widget.amountKind.color(context.palette) ?? context.palette.primary,
      // The whole card starts the edit and tints while the amount is typed.
      child: AppEditHighlight(
        focusNode: _amountFocus,
        controller: _controller,
        tone: widget.amountKind.color(context.palette) ?? context.palette.primary,
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Padding(
                  // The same room on both sides, so the figure stays centred and clear of the pencil in the corner.
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16 + AppSpacing.w16, vertical: AppSpacing.h12),
                  child: Column(
                    children: <Widget>[
                      Focus(
                        canRequestFocus: false,
                        onFocusChange: _focusChanged,
                        child: AppAmountInput(
                          controller: _controller,
                          focusNode: _amountFocus,
                          autofocus: widget.autofocus,
                          kind: widget.amountKind,
                          onChanged: (String text) => widget.onChanged(MoneyUtils.parse(text) ?? 0),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.suggestions.isNotEmpty)
                  // One row of equal chips across the card's width: picking one (and its check) never wraps the row.
                  Padding(
                    padding: EdgeInsets.fromLTRB(AppSpacing.w12, 0, AppSpacing.w12, AppSpacing.h12),
                    child: Row(
                      children: <Widget>[
                        for (final (int index, int amount) in widget.suggestions.indexed) ...<Widget>[
                          if (index > 0) SizedBox(width: AppSpacing.w8),
                          Expanded(
                            child: Semantics(
                              label: '${MoneyUtils.format(amount)}${l10n.currencySuffix}',
                              excludeSemantics: true,
                              child: AppChoiceChip(label: _short(l10n, amount), selected: widget.amount == amount, fill: true, onTap: () => _pick(amount)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
            // An amount card keeps its pencil in the top-right corner.
            if (widget.showEditIcon) Positioned(top: AppSpacing.h12, right: AppSpacing.w12, child: const AppEditIcon()),
          ],
        ),
      ),
    );
    if (kind == null || onKindChanged == null) return section;

    // Chi / Thu is a switch of its own, above the amount card.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSegmented<CategoryKind>(
          segments: <AppSegment<CategoryKind>>[
            AppSegment<CategoryKind>(CategoryKind.expense, l10n.addExpense),
            AppSegment<CategoryKind>(CategoryKind.income, l10n.addIncome),
          ],
          selected: kind,
          onChanged: onKindChanged,
        ),
        SizedBox(height: AppSpacing.h12),
        section,
      ],
    );
  }
}

/// Card 3: the rows that say where it belongs (category, source, time...), each opening its own sheet.
class TransactionInfoCard extends StatelessWidget {
  const TransactionInfoCard({super.key, required this.title, required this.rows, this.suggested = false});

  final String title;
  final List<Widget> rows;

  /// As on [TransactionTextCard].
  final bool suggested;

  @override
  Widget build(BuildContext context) {
    return AppCardSection(
      title: title,
      info: suggested ? const _SuggestedTag() : null,
      child: Column(
        children: <Widget>[
          for (final (int index, Widget row) in rows.indexed) ...<Widget>[if (index > 0) const AppDivider(), row],
        ],
      ),
    );
  }
}

/// "Suggested", set off from the card title it follows.
class _SuggestedTag extends StatelessWidget {
  const _SuggestedTag();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.w8),
      child: AppTagPill(label: AppLocalizations.of(context).confirmSuggested),
    );
  }
}
