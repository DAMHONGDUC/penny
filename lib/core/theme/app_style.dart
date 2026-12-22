import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// The two looks: Liquid Glass on iOS 26 and later; the classic look on older iOS and on Android.
typedef AppStyle = SDStyle;
typedef AppLook = SDLook;

extension AppLookContext on BuildContext {
  AppLook get look => sdLook;
}
