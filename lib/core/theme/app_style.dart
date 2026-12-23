import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// The two looks: Liquid Glass on iOS 26 and later; the classic look on older iOS and on Android.
typedef AppStyle = SDStyle;
typedef AppLook = SDLook;

/// Whether the app wears Android's own shapes: Material's bar with labels, plain icon buttons, a ripple, a squared add button.
final class AppSystemLook extends ThemeExtension<AppSystemLook> {
  const AppSystemLook({required this.android});

  final bool android;

  @override
  AppSystemLook copyWith({bool? android}) => AppSystemLook(android: android ?? this.android);

  @override
  AppSystemLook lerp(AppSystemLook? other, double t) => t < 0.5 ? this : other ?? this;
}

extension AppLookContext on BuildContext {
  AppLook get look => sdLook;

  /// True on Android; words and shapes that belong to the iPhone are left out there.
  bool get android => Theme.of(this).extension<AppSystemLook>()?.android ?? false;
}
