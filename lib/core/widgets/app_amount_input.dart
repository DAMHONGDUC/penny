import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/amount_input_formatter.dart';
import 'app_controls.dart';
import 'app_edit_highlight.dart';
import 'app_primitives.dart';
import 'app_text_field.dart';

/// The big amount entry: an optional overline label, the amount in display type, the currency suffix.
/// The whole block, label and suffix included and full width, is one tap target that opens the keyboard on the amount:
/// the number alone is a small target while it still reads 0.
class AppAmountInput extends StatefulWidget {
  const AppAmountInput({super.key, required this.controller, this.label, this.autofocus = false, this.onChanged, this.color, this.focusNode});

  final TextEditingController controller;
  final String? label;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// The figure's colour; null is the ink.
  final Color? color;

  /// Given by a card that tints while the figure is typed; owned here otherwise.
  final FocusNode? focusNode;

  @override
  State<AppAmountInput> createState() => _AppAmountInputState();
}

class _AppAmountInputState extends State<AppAmountInput> {
  final FocusNode _ownFocus = FocusNode();

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  void _focusAmount() {
    _focus.requestFocus();
    // A tap beside the number puts the cursor at its end, where the next digit goes.
    widget.controller.selection = TextSelection.collapsed(offset: widget.controller.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? label = widget.label;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focusAmount,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (label != null) ...<Widget>[
              // The label is part of the target; screen readers still reach the field itself.
              ExcludeSemantics(
                child: Text(label, textAlign: TextAlign.center, style: AppTypography.overline(palette)),
              ),
              SizedBox(height: AppSpacing.h8),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                // A figure wider than the room scrolls inside its field instead of pushing "đ" off the card.
                Flexible(
                  child: IntrinsicWidth(
                    child: AppTextField(
                      controller: widget.controller,
                      focusNode: _focus,
                      autofocus: widget.autofocus,
                      plain: true,
                      textAlign: TextAlign.center,
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                      style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular, color: widget.color),
                      onChanged: widget.onChanged,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.w4),
                Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: widget.color ?? palette.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A money row: the label on the left, the figure and "đ" at the end. A tap anywhere on the row opens the
/// keyboard with the cursor after the last digit, so the small figure is never the only target.
class AppAmountRow extends StatefulWidget {
  const AppAmountRow({super.key, required this.label, required this.controller, this.subtitle, this.emphasized = false, this.editable = false, this.onChanged});

  final String label;
  final String? subtitle;
  final bool emphasized;

  /// A saved value changed in place (a detail screen): the pencil after the figure says so.
  final bool editable;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<AppAmountRow> createState() => _AppAmountRowState();
}

class _AppAmountRowState extends State<AppAmountRow> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    // The whole row starts the edit and tints while the figure is typed.
    return AppEditHighlight(
      focusNode: _focus,
      controller: widget.controller,
      child: AppRow(
        label: widget.label,
        subtitle: widget.subtitle,
        emphasized: widget.emphasized,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            // As wide as the figure typed, so the label keeps one line.
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: AppSpacing.w24, maxWidth: AppSpacing.valueMaxWidth),
              child: IntrinsicWidth(
                child: AppTextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  plain: true,
                  textAlign: TextAlign.end,
                  hint: '0',
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                  style: AppTypography.amount(palette),
                  onChanged: widget.onChanged,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.w4),
            Text(AppLocalizations.of(context).currencySuffix, style: AppTypography.body(palette).copyWith(color: palette.muted)),
            if (widget.editable) ...<Widget>[SizedBox(width: AppSpacing.w8), const AppEditIcon()],
          ],
        ),
      ),
    );
  }
}
