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
  test('a line reads [feature/flow/action] - outcome data', () {
    String line(LogFlow flow, String step, String outcome, Map<String, Object?> data) => '[${AppLogger.tag(flow, step)}] ${AppLogger.text(outcome, data)}';

    expect(line(LogFlow.settings, 'demo/switch', 'done', <String, Object?>{'on': true}), '[settings/demo/switch] - done {on: true}');
    expect(line(LogFlow.startup, 'boot/dateSymbols', 'done', const <String, Object?>{}), '[startup/boot/dateSymbols] - done');
  });

  test('an error is reported under the step that failed', () {
    final _Reports reports = _Reports();

    AppLogger.attach(reports);
    addTearDown(() => AppLogger.attach(const NoopCrashReporter()));
    AppLogger.error(LogFlow.bills, 'photo/save', StateError('full'), StackTrace.current, <String, Object?>{'id': 't1'});

    expect(reports.lines, <String>['bills: photo/save failed {id: t1}']);
  });
}
