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

  /// Colour boost of what shows through the glass (1 leaves it as is); Apple's glass reads vivid, not grey.
  static const double glassVibrancy = 1.6;

  /// How much of its brightness the rim keeps on the side away from the light.
  static const double glassRimFade = 0.25;

  /// A colour matrix that scales saturation by [amount], using the Rec. 709 luma weights.
  static List<double> saturate(double amount) {
    const double r = 0.2126;
    const double g = 0.7152;
    const double b = 0.0722;
    final double rest = 1 - amount;

    return <double>[
      r * rest + amount, g * rest, b * rest, 0, 0, //
      r * rest, g * rest + amount, b * rest, 0, 0, //
      r * rest, g * rest, b * rest + amount, 0, 0, //
      0, 0, 0, 1, 0,
    ];
  }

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
