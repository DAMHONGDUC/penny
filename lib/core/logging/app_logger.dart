import 'dart:developer' as developer;

import 'package:system_design_core/common.dart';

/// Flow tags: the feature a log line belongs to, its first part.
enum LogFlow { startup, sync, lock, transactions, categories, stats, settings, database, notifications, qr, fixedBills, budget, bills, export, receipts, account, permissions, wallets, navigation, ai, quickNote }

/// The one logger. Every line reads `[feature/flow/action] - what happened {data}`; `step` is `flow/action` in camelCase.
/// Green `info`: a normal step. Yellow `special`, `warning`: worth noticing. Red `error`: failed, and reported.
final class AppLogger {
  static const String _green = '\x1B[22;32m';
  static const String _yellow = '\x1B[22;33m';
  static const String _red = '\x1B[22;31m';
  static const String _reset = '\x1B[0m';

  /// How long after a failure an error notice is still taken to be about it.
  static const Duration noticeWindow = Duration(seconds: 30);

  /// The last failure no error notice has told the user about yet.
  static ({String reason, Object error, StackTrace stackTrace, DateTime at})? _unseen;

  static void info(LogFlow flow, String step, String message, [Map<String, Object?> data = const <String, Object?>{}]) => _line(_green, 800, flow, step, message, data);

  /// A normal step that changes where the user is or what the app works on: a new screen, sign-in, sample data.
  static void special(LogFlow flow, String step, String message, [Map<String, Object?> data = const <String, Object?>{}]) => _line(_yellow, 800, flow, step, message, data);

  static void warning(LogFlow flow, String step, String message, [Map<String, Object?> data = const <String, Object?>{}]) => _line(_yellow, 900, flow, step, message, data);

  /// A caught failure: printed with its data, reported without it.
  static void error(
    LogFlow flow,
    String step,
    String message,
    Object error,
    StackTrace stackTrace, [
    Map<String, Object?> data = const <String, Object?>{},
  ]) {
    final String reason = _reported(flow, step, message);

    _print(_red, 1000, flow, step, message, data, error, stackTrace);
    _unseen = (reason: reason, error: error, stackTrace: stackTrace, at: DateTime.now());
    SDCrashReporter.instance.recordError(reason, error: error, stackTrace: stackTrace);
  }

  /// Called before an error notice shows. The failure behind it goes out as fatal, the only kind Crashlytics sends at once;
  /// a notice with no failure behind it (a code not found) is a plain report, sent when the app next opens.
  static void errorNotice() {
    final ({String reason, Object error, StackTrace stackTrace, DateTime at})? failure = _unseen;

    _unseen = null;
    if (failure != null && DateTime.now().difference(failure.at) < noticeWindow) {
      SDCrashReporter.instance.recordFatal(failure.reason, error: failure.error, stackTrace: failure.stackTrace);

      return;
    }
    SDCrashReporter.instance.recordError('notice/error: an error notice with no failure logged', stackTrace: StackTrace.current);
  }

  /// A failure nobody caught, which counts as a crash; only the startup hooks call it.
  static void fatal(
    LogFlow flow,
    String step,
    String message,
    Object error,
    StackTrace stackTrace, [
    Map<String, Object?> data = const <String, Object?>{},
  ]) {
    _print(_red, 1200, flow, step, message, data, error, stackTrace);
    SDCrashReporter.instance.recordFatal(_reported(flow, step, message), error: error, stackTrace: stackTrace);
  }

  /// Also left with the crash reporter, so a report says what led to it.
  static void _line(String colour, int level, LogFlow flow, String step, String message, Map<String, Object?> data) {
    _print(colour, level, flow, step, message, data);
    SDCrashReporter.instance.log(_reported(flow, step, message));
  }

  static void _print(String colour, int level, LogFlow flow, String step, String message, Map<String, Object?> data, [Object? error, StackTrace? stackTrace]) =>
      developer.log(_paint(colour, text(message, data)), name: _paint(colour, tag(flow, step)), level: level, error: error, stackTrace: stackTrace);

  /// Never the data: it can hold amounts, notes and payees, and this leaves the phone.
  static String _reported(LogFlow flow, String step, String message) => '${tag(flow, step)}: $message';

  /// `feature/flow/action`; the console puts the brackets around it.
  static String tag(LogFlow flow, String step) => '${flow.name}/$step';

  /// `- transaction added {id: 1}`: what happened, then the data when there is any.
  static String text(String message, Map<String, Object?> data) => data.isEmpty ? '- $message' : '- $message $data';

  static String _paint(String colour, String text) => '$colour$text$_reset';
}
