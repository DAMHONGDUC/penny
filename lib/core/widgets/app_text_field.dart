import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/first_letter_formatter.dart';

/// The one text input: every field in the app is this, so they share fill, focus ring and the light [AppPalette.hint] placeholder.
/// The error line is text, never colour alone.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.autofocus = false,
    this.inputFormatters,
    this.style,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.textAlign = TextAlign.start,
    this.plain = false,
    this.focusNode,
    this.minLines,
    this.maxLines = 1,
    this.capitalize = false,
  });

  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? style;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextAlign textAlign;

  /// No fill and no border: the field sits inside a row or under a big amount.
  final bool plain;

  /// Lets a larger area around the field (a label, a currency suffix) give it focus.
  final FocusNode? focusNode;

  /// Height in lines; a note box opens at three, the text wraps and scrolls inside it past [maxLines].
  final int? minLines;
  final int? maxLines;

  /// A title or description: each sentence starts with a capital, the first letter always.
  final bool capitalize;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final OutlineInputBorder border = OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.r12), borderSide: BorderSide.none);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: keyboardType,
      obscureText: obscureText,
      autofocus: autofocus,
      inputFormatters: capitalize ? <TextInputFormatter>[...?inputFormatters, const FirstLetterUpperFormatter()] : inputFormatters,
      textCapitalization: capitalize ? TextCapitalization.sentences : TextCapitalization.none,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      textAlign: textAlign,
      cursorColor: palette.primary,
      style: style ?? AppTypography.body(palette),
      decoration: InputDecoration(
        hintText: hint,
        // Same metrics as the text, so a large amount hint sits on the cursor's baseline.
        hintStyle: (style ?? AppTypography.body(palette)).copyWith(color: palette.hint),
        errorText: errorText,
        errorStyle: AppTypography.caption(palette).copyWith(color: palette.danger),
        filled: !plain,
        fillColor: palette.chip,
        isDense: plain,
        contentPadding: plain ? EdgeInsets.zero : EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        border: border,
        enabledBorder: border,
        focusedBorder: plain ? border : border.copyWith(borderSide: BorderSide(color: palette.primary)),
        errorBorder: border.copyWith(borderSide: BorderSide(color: palette.danger)),
        focusedErrorBorder: border.copyWith(borderSide: BorderSide(color: palette.danger)),
      ),
    );
  }
}
