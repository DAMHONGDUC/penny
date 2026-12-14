import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/sync/domain/sync_plan.dart';

void main() {
  SyncAction decide(int local, int cloud, {required bool dirty}) => SyncPlan.decide(localRev: local, cloudRev: cloud, dirty: dirty);

  test('the first device to sign in fills an empty cloud', () {
    expect(decide(0, 0, dirty: false), SyncAction.upload);
    expect(decide(0, 0, dirty: true), SyncAction.upload);
  });

  test('nothing new anywhere does nothing', () => expect(decide(4, 4, dirty: false), SyncAction.nothing));

  test('changes made only here go up', () => expect(decide(4, 4, dirty: true), SyncAction.upload));

  test('changes made only on another device come down', () => expect(decide(4, 6, dirty: false), SyncAction.download));

  test('changes on both sides are merged', () => expect(decide(4, 6, dirty: true), SyncAction.merge));

  test('a new phone with its own records merges them with the cloud instead of losing them', () => expect(decide(0, 3, dirty: true), SyncAction.merge));
}
