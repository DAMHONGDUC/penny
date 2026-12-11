import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/firebase/cloud_write.dart';
import 'package:penny/core/logging/app_logger.dart';

void main() {
  tearDown(() => CloudWrite.readOnly = false);

  test('a write is started when the session is not read-only', () async {
    int started = 0;

    CloudWrite.send(LogFlow.transactions, 'add', () async => started++);
    await Future<void>.delayed(Duration.zero);

    expect(started, 1);
  });

  test('after an offline unlock a write is refused before it starts', () {
    int started = 0;

    CloudWrite.readOnly = true;

    expect(() => CloudWrite.send(LogFlow.transactions, 'add', () async => started++), throwsA(isA<CloudReadOnlyException>()));
    expect(started, 0);
  });
}
