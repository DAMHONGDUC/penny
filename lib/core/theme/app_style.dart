import 'package:material_ui/material_ui.dart';
import 'package:system_design_v6/v6.dart';

/// The two looks: Liquid Glass on iOS 26 and later; the classic look on older iOS and on Android.
typedef AppStyle = SdStyleV6;
typedef AppLook = SdLookV6;

extension AppLookContext on BuildContext {
  AppLook get look => sdLook6;
}
