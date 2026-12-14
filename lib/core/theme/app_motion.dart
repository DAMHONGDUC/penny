import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Durations, curves and haptics from PLAN.md §2.7. Feature code never types a Duration.
final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve enter = Easing.emphasizedDecelerate;
  static const Curve exit = Easing.emphasizedAccelerate;

  /// Reduce Motion (iOS) / Remove animations (Android) turns transitions into a short fade or nothing.
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration duration) => reduced(context) ? Duration.zero : duration;

  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> success() => HapticFeedback.lightImpact();

  /// A firm tap felt when a hold changes mode, such as entering edit mode by holding a tile.
  static Future<void> hold() => HapticFeedback.mediumImpact();

  static Future<void> failure() => HapticFeedback.heavyImpact();
}
