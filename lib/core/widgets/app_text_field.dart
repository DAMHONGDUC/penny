import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Filled text field in the app's colours; the error line is text, never colour alone.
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

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final OutlineInputBorder border = OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.r12), borderSide: BorderSide.none);

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      cursorColor: palette.primary,
      style: style ?? AppTypography.body(palette),
      decoration: InputDecoration(
        hintText: hint,
        // Same metrics as the text, so a large amount hint sits on the cursor's baseline.
        hintStyle: (style ?? AppTypography.body(palette)).copyWith(color: palette.faint),
        errorText: errorText,
        errorStyle: AppTypography.caption(palette).copyWith(color: palette.danger),
        filled: true,
        fillColor: palette.chip,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: palette.primary)),
        errorBorder: border.copyWith(borderSide: BorderSide(color: palette.danger)),
        focusedErrorBorder: border.copyWith(borderSide: BorderSide(color: palette.danger)),
      ),
    );
  }
}
