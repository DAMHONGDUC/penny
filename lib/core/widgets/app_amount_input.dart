import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/amount_input_formatter.dart';
import 'app_text_field.dart';

/// The big amount entry: an optional overline label, the amount in display type, the currency suffix.
/// The whole block, label and suffix included and full width, is one tap target that opens the keyboard on the amount:
/// the number alone is a small target while it still reads 0.
class AppAmountInput extends StatefulWidget {
  const AppAmountInput({super.key, required this.controller, this.label, this.autofocus = false, this.onChanged});

  final TextEditingController controller;
  final String? label;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  State<AppAmountInput> createState() => _AppAmountInputState();
}

class _AppAmountInputState extends State<AppAmountInput> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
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
              ExcludeSemantics(child: Text(label, textAlign: TextAlign.center, style: AppTypography.overline(palette))),
              SizedBox(height: AppSpacing.h8),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                IntrinsicWidth(
                  child: AppTextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    plain: true,
                    textAlign: TextAlign.center,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                    style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular),
                    onChanged: widget.onChanged,
                  ),
                ),
                SizedBox(width: AppSpacing.w4),
                Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: palette.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
