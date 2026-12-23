import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../logging/app_logger.dart';
import '../theme/app_motion.dart';

/// One check behind an action button: [missing] when it is not met; [key] is the [AppFormErrors.anchor] above its field.
typedef AppFormCheck = ({bool missing, GlobalKey key});

/// The rule for every action button: a tap with something unmet shows every error line, then scrolls to the first.
/// The form turns its error lines on, then calls [reveal] with its checks in screen order.
abstract final class AppFormErrors {
  /// Where the field lands in its scroll view: a little below the top, so the label above it shows too.
  static const double _alignment = 0.1;

  /// A form keeps every field built, so one scrolled far away can still be found.
  static const ScrollCacheExtent formCache = ScrollCacheExtent.pixels(4000);

  /// A zero-size mark placed just above a checked field; the scroll brings it, and the field under it, into view.
  static Widget anchor(GlobalKey key) {
    return SizedBox.shrink(key: key);
  }

  /// True when every check is met; otherwise scrolls to the first unmet field after this frame and buzzes.
  static bool passes(LogFlow flow, List<AppFormCheck> checks) {
    final AppFormCheck? first = checks.where((AppFormCheck c) => c.missing).firstOrNull;

    if (first == null) return true;
    AppLogger.special(flow, 'form/blocked', 'a required field is empty, the button did nothing', <String, Object?>{'unmet': checks.where((AppFormCheck c) => c.missing).length});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? field = first.key.currentContext;

      if (field == null || !field.mounted) return;
      unawaited(Scrollable.ensureVisible(field, alignment: _alignment, duration: AppMotion.base, curve: Curves.easeOutCubic));
    });
    unawaited(AppMotion.failure());

    return false;
  }
}
