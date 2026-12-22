import 'dart:developer' as developer;

import 'crash_reporter.dart';

/// Flow tags: the feature a log line belongs to, its first part.
enum LogFlow { startup, sync, lock, transactions, categories, stats, settings, database, notifications, qr, fixedBills, budget, bills, export, receipts, account, permissions, wallets, navigation }

/// The one logger. Every line reads `[feature/flow/action] - what happened {data}`; `step` is `flow/action` in camelCase.
/// Blue `info`: a normal step. Yellow `special`, `warning`: worth noticing. Red `error`: failed, and reported.
final class AppLogger {
  /// VS Code's own info blue, #59a4f9, as in "Restarted application"; the palette's blue is darker.
  static const String _blue = '\x1B[22;38;2;89;164;249m';
  static const String _yellow = '\x1B[22;33m';
  static const String _red = '\x1B[22;31m';
  static const String _reset = '\x1B[0m';

  static CrashReporter _reporter = const NoopCrashReporter();

  static void attach(CrashReporter reporter) {
    _reporter = reporter;
  }

  static void info(LogFlow flow, String step, String message, [Map<String, Object?> data = const <String, Object?>{}]) =>
      developer.log(_paint(_blue, text(message, data)), name: _paint(_blue, tag(flow, step)), level: 800);

  /// A normal step that changes where the user is or what the app works on: a new screen, sign-in, sample data.
  static void special(LogFlow flow, String step, String message, [Map<String, Object?> data = const <String, Object?>{}]) =>
      developer.log(_paint(_yellow, text(message, data)), name: _paint(_yellow, tag(flow, step)), level: 800);

  static void warning(LogFlow flow, String step, String message, [Map<String, Object?> data = const <String, Object?>{}]) =>
      developer.log(_paint(_yellow, text(message, data)), name: _paint(_yellow, tag(flow, step)), level: 900);

  static void error(
    LogFlow flow,
    String step,
    String message,
    Object error,
    StackTrace stackTrace, [
    Map<String, Object?> data = const <String, Object?>{},
  ]) {
    developer.log(_paint(_red, text(message, data)), name: _paint(_red, tag(flow, step)), level: 1000, error: error, stackTrace: stackTrace);
    _reporter.report(flow: flow.name, message: '$step: $message', error: error, stackTrace: stackTrace, data: data);
  }

  /// `feature/flow/action`; the console puts the brackets around it.
  static String tag(LogFlow flow, String step) => '${flow.name}/$step';

  /// `- transaction added {id: 1}`: what happened, then the data when there is any.
  static String text(String message, Map<String, Object?> data) => data.isEmpty ? '- $message' : '- $message $data';

  static String _paint(String colour, String text) => '$colour$text$_reset';
}
