import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/amount_input_formatter.dart';
import '../utils/money_utils.dart';
import 'app_controls.dart';
import 'app_edit_highlight.dart';
import 'app_primitives.dart';
import 'app_text_field.dart';

/// What an amount is, which sets its sign and colour (owner's rule): money out is red with "−", money in green with
/// "+", a fixed expense yellow with "−", a fixed income green with "+". [plain] is a figure that is not a flow
/// (a limit, a target, a debt, a filter bound): no sign, the ink.
enum AmountKind {
  expense,
  income,
  fixedExpense,
  fixedIncome,
  plain;

  /// The kind of a record or bill from its two flags.
  static AmountKind of({required bool income, bool fixed = false}) => income
      ? (fixed ? AmountKind.fixedIncome : AmountKind.income)
      : (fixed ? AmountKind.fixedExpense : AmountKind.expense);

  bool get isIncome =>
      this == AmountKind.income || this == AmountKind.fixedIncome;

  /// "+" or "−" (U+2212, as [MoneyUtils.signed]); empty for [plain].
  String get sign => switch (this) {
    AmountKind.plain => '',
    AmountKind.income || AmountKind.fixedIncome => '+',
    AmountKind.expense || AmountKind.fixedExpense => '−',
  };

  /// The figure's colour; null is the ink.
  Color? color(AppPalette palette) => this == AmountKind.plain
      ? null
      : palette.amountColor(
          income: isIncome,
          fixedBill:
              this == AmountKind.fixedExpense || this == AmountKind.fixedIncome,
        );
}

/// How big an amount field is drawn.
enum AmountFieldSize {
  /// The figure in display type, the amount card of a screen.
  display,

  /// The figure in row type, at the end of a money row.
  row,

  /// A filled box with a hint, such as a filter bound.
  box,
}

/// The one amount input every screen goes through: the sign and colour of its [kind] up front, the figure grouped
/// as it is typed, the currency after it, and at most [AmountInputFormatter.maxAmount]: a keystroke past that cap is
/// refused. The cap is told by [maxCaption], always shown under the amount's title outside its card.
class AppAmountField extends StatefulWidget {
  const AppAmountField({
    super.key,
    required this.controller,
    required this.kind,
    this.size = AmountFieldSize.display,
    this.textAlign = TextAlign.center,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
    this.hint = '0',
    this.onChanged,
  });

  final TextEditingController controller;
  final AmountKind kind;
  final AmountFieldSize size;

  /// Where the figure sits in the room it has.
  final TextAlign textAlign;
  final FocusNode? focusNode;
  final bool autofocus;

  /// A figure fixed elsewhere (a QR code with its amount): shown with its sign, never typed.
  final bool readOnly;
  final String hint;

  final ValueChanged<String>? onChanged;

  /// "Tối đa 999.999.999đ": the cap, in the warning yellow, under the amount's title outside its card.
  static String maxCaption(BuildContext context) =>
      AppLocalizations.of(context).amountMax(MoneyUtils.format(AmountInputFormatter.maxAmount));

  @override
  State<AppAmountField> createState() => _AppAmountFieldState();
}

class _AppAmountFieldState extends State<AppAmountField> {
  final AmountInputFormatter _formatter = AmountInputFormatter();

  CrossAxisAlignment get _cross => switch (widget.textAlign) {
    TextAlign.center => CrossAxisAlignment.center,
    TextAlign.end || TextAlign.right => CrossAxisAlignment.end,
    _ => CrossAxisAlignment.start,
  };

  static TextStyle _scaled(TextStyle style, double scale) => scale >= 1
      ? style
      : style.copyWith(fontSize: (style.fontSize ?? 14) * scale);

  /// How much the display type shrinks so "−999.999.999đ" fits [maxWidth]; 1 when it already fits.
  double _fitScale(
    BuildContext context,
    TextStyle figure,
    TextStyle suffix,
    String currency,
    double maxWidth,
  ) {
    if (!maxWidth.isFinite) return 1;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    double widthOf(String text, TextStyle style) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final double width = painter.width;
      painter.dispose();

      return width;
    }

    // The cursor after the last digit and the field's caret margin take room too.
    final double widest =
        widthOf(
          '${widget.kind.sign}${MoneyUtils.format(AmountInputFormatter.maxAmount)}',
          figure,
        ) +
        AppSpacing.w4 +
        widthOf(currency, suffix) +
        AppSpacing.w12;

    return widest <= maxWidth ? 1 : maxWidth / widest;
  }

  Widget _figureRow(
    TextStyle figure,
    TextStyle suffix,
    String currency, {
    required bool display,
  }) {
    final String sign = widget.kind.sign;
    final Widget input = widget.readOnly
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(widget.controller.text, style: figure),
          )
        : IntrinsicWidth(
            child: AppTextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              plain: true,
              textAlign: widget.textAlign,
              hint: widget.hint,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[_formatter],
              style: figure,
              onChanged: widget.onChanged,
            ),
          );

    return Row(
      mainAxisSize: display ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: switch (_cross) {
        CrossAxisAlignment.center => MainAxisAlignment.center,
        CrossAxisAlignment.end => MainAxisAlignment.end,
        _ => MainAxisAlignment.start,
      },
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        if (sign.isNotEmpty) Text(sign, style: figure),
        // Still flexible: a figure the type was sized for never needs it, but the room can change under it.
        if (display)
          Flexible(child: input)
        else
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: AppSpacing.w24,
              maxWidth: AppSpacing.valueMaxWidth,
            ),
            child: input,
          ),
        SizedBox(width: AppSpacing.w4),
        Text(currency, style: suffix),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color? color = widget.kind.color(palette);

    if (widget.size == AmountFieldSize.box) {
      return AppTextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        hint: widget.hint,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[_formatter],
        textInputAction: TextInputAction.done,
        textAlign: widget.textAlign,
        style: AppTypography.body(palette)
            .copyWith(fontFeatures: AppTypography.tabular, color: color),
        onChanged: widget.onChanged,
      );
    }

    final bool display = widget.size == AmountFieldSize.display;
    final TextStyle figure =
        (display
                ? AppTypography.display(palette)
                      .copyWith(fontFeatures: AppTypography.tabular)
                : AppTypography.amount(palette))
            .copyWith(color: color);
    final TextStyle suffix = display
        ? AppTypography.title(palette).copyWith(color: color ?? palette.muted)
        : AppTypography.body(palette).copyWith(color: palette.muted);

    // The display figure is sized so the largest amount allowed, sign and "đ" included, fits the room in full.
    final Widget figureRow = display
        ? LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double scale = _fitScale(
                context,
                figure,
                suffix,
                l10n.currencySuffix,
                constraints.maxWidth,
              );

              return _figureRow(
                _scaled(figure, scale),
                _scaled(suffix, scale),
                l10n.currencySuffix,
                display: true,
              );
            },
          )
        : _figureRow(figure, suffix, l10n.currencySuffix, display: false);

    return figureRow;
  }
}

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
