import 'dart:developer' as developer;

import 'crash_reporter.dart';

/// Flow tags: every log line names one, so a flow filters as one.
enum LogFlow { startup, sync, lock, transactions, categories, stats, settings, backup, database, notifications, qr, fixedBills, budget, bills, export, receipts, account, permissions, wallets }

/// The one logger. `warning` prints; `error` prints and reports.
final class AppLogger {
  static CrashReporter _reporter = const NoopCrashReporter();

  static void attach(CrashReporter reporter) {
    _reporter = reporter;
  }

  static void info(LogFlow flow, String message, [Map<String, Object?> data = const <String, Object?>{}]) {
    developer.log('$message ${_format(data)}', name: flow.name, level: 800);
  }

  static void warning(LogFlow flow, String message, [Map<String, Object?> data = const <String, Object?>{}]) {
    developer.log('$message ${_format(data)}', name: flow.name, level: 900);
  }

  static void error(
    LogFlow flow,
    String message,
    Object error,
    StackTrace stackTrace, [
    Map<String, Object?> data = const <String, Object?>{},
  ]) {
    developer.log('$message ${_format(data)}', name: flow.name, level: 1000, error: error, stackTrace: stackTrace);
    _reporter.report(flow: flow.name, message: message, error: error, stackTrace: stackTrace, data: data);
  }

  static String _format(Map<String, Object?> data) => data.isEmpty ? '' : data.toString();
}
