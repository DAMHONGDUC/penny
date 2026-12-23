import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../router/swipe_back_transitions_builder.dart';
import 'app_palette.dart';
import 'app_style.dart';

/// Builds the light and dark [ThemeData] from the palette; nothing else defines colours.
final class AppTheme {
  static ThemeData light([AppStyle style = AppStyle.classic, bool android = false]) => _from(AppPalette.light, Brightness.light, style, android);

  static ThemeData dark([AppStyle style = AppStyle.classic, bool android = false]) => _from(AppPalette.dark, Brightness.dark, style, android);

  /// The clock and battery stand out on that theme's page; the root sets it, so a dark screen's own choice ends with it.
  static SystemUiOverlayStyle statusBar(Brightness brightness) {
    return SystemUiOverlayStyle(
      statusBarBrightness: brightness,
      statusBarIconBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark,
    );
  }

  static ThemeData _from(AppPalette palette, Brightness brightness, AppStyle style, bool android) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      surface: palette.surface,
      onSurface: palette.ink,
      error: palette.danger,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      fontFamily: palette.fontFamily,
      // A calm press on every card, row and tile: a faint wash, no hover tint; Android adds its own ripple.
      splashFactory: android ? InkSparkle.splashFactory : NoSplash.splashFactory,
      highlightColor: palette.pressed,
      hoverColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(),
        },
      ),
      extensions: <ThemeExtension<dynamic>>[palette, AppLook(style), AppSystemLook(android: android)],
    );
  }
}
