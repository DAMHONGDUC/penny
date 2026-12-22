import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/logging/app_logger.dart';
import 'package:penny/core/logging/crash_reporter.dart';

final class _Reports implements CrashReporter {
  final List<String> lines = <String>[];

  @override
  void report({required String flow, required String message, required Object error, required StackTrace stackTrace, required Map<String, Object?> data}) =>
      lines.add('$flow: $message $data');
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

  test('an error is reported under the step that failed', () {
    final _Reports reports = _Reports();

    AppLogger.attach(reports);
    addTearDown(() => AppLogger.attach(const NoopCrashReporter()));
    AppLogger.error(LogFlow.bills, 'photo/save', 'could not save the photo', StateError('full'), StackTrace.current, <String, Object?>{'id': 't1'});

    expect(reports.lines, <String>['bills: photo/save: could not save the photo {id: t1}']);
  });
}
