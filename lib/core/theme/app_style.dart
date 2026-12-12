import 'package:material_ui/material_ui.dart';

/// The two looks: Liquid Glass on iOS 26 and later; the classic look on older iOS and on Android.
enum AppStyle { classic, glass }

/// Picks the look from the platform, and carries it in the theme so any widget can read it.
final class AppLook extends ThemeExtension<AppLook> {
  const AppLook(this.style);

  /// The first iOS with Liquid Glass.
  static const int glassFromIos = 26;

  /// Blur behind a glass surface, in logical pixels.
  static const double glassBlur = 24;

  final AppStyle style;

  bool get glass => style == AppStyle.glass;

  /// [osVersion] is `Platform.operatingSystemVersion`, e.g. "Version 26.1 (Build 23B74)" on iOS.
  static AppStyle detect({required bool isIos, required String osVersion}) {
    final int major = iosMajor(osVersion) ?? 0;

    return isIos && major >= glassFromIos ? AppStyle.glass : AppStyle.classic;
  }

  static int? iosMajor(String osVersion) => int.tryParse(RegExp(r'(\d+)\.\d+').firstMatch(osVersion)?.group(1) ?? '');

  @override
  AppLook copyWith({AppStyle? style}) => AppLook(style ?? this.style);

  @override
  AppLook lerp(covariant AppLook? other, double t) => t < 0.5 || other == null ? this : other;
}

extension AppLookContext on BuildContext {
  /// Classic when the theme carries no look, as in a bare test widget.
  AppLook get look => Theme.of(this).extension<AppLook>() ?? const AppLook(AppStyle.classic);
}
