import 'package:go_router/go_router.dart';

import '../logging/app_logger.dart';
import 'app_routes.dart';

/// Logs every change of screen, back swipes included: it listens to the router itself, not to the taps.
final class RouteLogger {
  RouteLogger(this._router, {this._log = _print}) {
    _router.routerDelegate.addListener(_onChange);
  }

  /// Parameters safe to print; the others carry what the user typed, or a whole link.
  static const Set<String> _printed = <String>{AppRoutes.idParam, AppRoutes.kindParam, AppRoutes.modeParam, AppRoutes.potParam};

  final GoRouter _router;
  final void Function(String change) _log;
  String? _current;

  void dispose() => _router.routerDelegate.removeListener(_onChange);

  void _onChange() {
    if (_router.routerDelegate.currentConfiguration.isEmpty) return;
    final String next = describe(_router.state.uri);

    // The router also reports a refresh that stays on the same screen.
    if (next == _current) return;
    _log(_current == null ? 'opened $next' : '$_current => $next');
    _current = next;
  }

  static void _print(String change) => AppLogger.special(LogFlow.navigation, 'route/change', change);

  /// The path, then the parameters safe to print: `/wallet {id: momo}`.
  static String describe(Uri uri) {
    final Map<String, String> shown = <String, String>{
      for (final MapEntry<String, String> entry in uri.queryParameters.entries)
        if (_printed.contains(entry.key)) entry.key: entry.value,
    };

    return shown.isEmpty ? uri.path : '${uri.path} $shown';
  }
}
