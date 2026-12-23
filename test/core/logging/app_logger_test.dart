import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/logging/app_logger.dart';
import 'package:system_design_core/common.dart';

final class _Reports implements SDCrashReporter {
  final List<String> lines = <String>[];

  @override
  void recordError(String reason, {Object? error, StackTrace? stackTrace}) => lines.add('error $reason');

  @override
  void recordFatal(String reason, {Object? error, StackTrace? stackTrace}) => lines.add('fatal $reason');

  @override
  void log(String message) => lines.add('log $message');

  @override
  void setUserId(String? uid) {}
}

void main() {
  test('a line reads [feature/flow/action] - what happened {data}', () {
    String line(LogFlow flow, String step, String message, Map<String, Object?> data) => '[${AppLogger.tag(flow, step)}] ${AppLogger.text(message, data)}';

    expect(
      line(LogFlow.transactions, 'transaction/add', 'transaction added', <String, Object?>{'amount': 888}),
      '[transactions/transaction/add] - transaction added {amount: 888}',
    );
    expect(line(LogFlow.account, 'session/signOut', 'signed out', const <String, Object?>{}), '[account/session/signOut] - signed out');
  });

  test('every line reaches the crash reporter by its kind, never with its data', () {
    final _Reports reports = _Reports();

    SDCrashReporter.attach(reports);
    addTearDown(SDCrashReporter.detach);
    AppLogger.info(LogFlow.transactions, 'transaction/add', 'transaction added', <String, Object?>{'amount': 888});
    AppLogger.error(LogFlow.bills, 'photo/save', 'could not save the photo', StateError('full'), StackTrace.current, <String, Object?>{'id': 't1'});
    AppLogger.fatal(LogFlow.startup, 'app/uncaughtError', 'error nobody caught', StateError('lost'), StackTrace.current);

    expect(reports.lines, <String>[
      'log transactions/transaction/add: transaction added',
      'error bills/photo/save: could not save the photo',
      'fatal startup/app/uncaughtError: error nobody caught',
    ]);
  });
}
