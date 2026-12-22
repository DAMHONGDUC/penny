import 'dart:developer' as developer;

import 'crash_reporter.dart';

/// Flow tags: the feature a log line belongs to, its first part.
enum LogFlow { startup, sync, lock, transactions, categories, stats, settings, database, notifications, qr, fixedBills, budget, bills, export, receipts, account, permissions, wallets }

/// The one logger. Every line reads `[feature/flow/action] - data`, such as `[settings/demo/switch] - {on: true}`.
/// `step` is `flow/action`, each in camelCase, naming what was attempted. `warning` prints; `error` prints and reports.
final class AppLogger {
  static CrashReporter _reporter = const NoopCrashReporter();

  static void attach(CrashReporter reporter) {
    _reporter = reporter;
  }

  static void info(LogFlow flow, String step, [Map<String, Object?> data = const <String, Object?>{}]) {
    developer.log(text('done', data), name: tag(flow, step), level: 800);
  }

  static void warning(LogFlow flow, String step, [Map<String, Object?> data = const <String, Object?>{}]) {
    developer.log(text('warning', data), name: tag(flow, step), level: 900);
  }

  static void error(
    LogFlow flow,
    String step,
    Object error,
    StackTrace stackTrace, [
    Map<String, Object?> data = const <String, Object?>{},
  ]) {
    developer.log(text('failed', data), name: tag(flow, step), level: 1000, error: error, stackTrace: stackTrace);
    _reporter.report(flow: flow.name, message: '$step failed', error: error, stackTrace: stackTrace, data: data);
  }

  /// `feature/flow/action`; the console puts the brackets around it.
  static String tag(LogFlow flow, String step) => '${flow.name}/$step';

  /// `- done {id: 1}`: how it went, then the data when there is any.
  static String text(String outcome, Map<String, Object?> data) => data.isEmpty ? '- $outcome' : '- $outcome $data';
}
