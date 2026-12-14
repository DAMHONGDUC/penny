import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_spacing.dart';

/// The type scale: 4 sizes, 2 weights, tabular figures for amounts.
/// Colour is applied at the call site with [TextStyle.copyWith] only when it differs from ink.
final class AppTypography {
  static const String fontFamily = 'BeVietnamPro';
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight semibold = FontWeight.w600;
  static const List<FontFeature> tabular = <FontFeature>[FontFeature.tabularFigures()];

  static TextStyle display(AppPalette palette) => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppSpacing.sp44,
        fontWeight: semibold,
        height: 1.1,
        letterSpacing: -1.2,
        color: palette.ink,
        fontFeatures: tabular,
      );

  static TextStyle title(AppPalette palette) => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppSpacing.sp20,
        fontWeight: semibold,
        color: palette.ink,
      );

  static TextStyle body(AppPalette palette) => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppSpacing.sp15,
        fontWeight: regular,
        color: palette.ink,
      );

  static TextStyle bodyStrong(AppPalette palette) => body(palette).copyWith(fontWeight: semibold);

  static TextStyle amount(AppPalette palette) => bodyStrong(palette).copyWith(fontFeatures: tabular);

  static TextStyle caption(AppPalette palette) => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppSpacing.sp12,
        fontWeight: regular,
        color: palette.muted,
      );

  /// A note under a card title (such as the amount cap): a step smaller than the title, so it reads as an aside.
  static TextStyle note(AppPalette palette) => caption(palette).copyWith(fontSize: AppSpacing.sp10);

  static TextStyle captionStrong(AppPalette palette) => caption(palette).copyWith(fontWeight: semibold);

  /// Section and card titles, in sentence case ("Security"), never all caps.
  static TextStyle overline(AppPalette palette) => captionStrong(palette);
}
