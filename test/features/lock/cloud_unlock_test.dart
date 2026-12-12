import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/platform/secure_enclave.dart';
import 'package:penny/features/account/domain/account_gateway.dart';
import 'package:penny/features/account/providers.dart';
import 'package:penny/features/lock/data/cloud_unlock_gate.dart';
import 'package:penny/features/lock/domain/server_unlock.dart';
import 'package:penny/features/lock/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers each call with the next outcome in line.
final class _ScriptedUnlock implements ServerUnlock {
  _ScriptedUnlock(this.unlocks, this.signIns);

  final List<CloudUnlockOutcome> unlocks;
  final List<CloudUnlockOutcome> signIns;

  @override
  Future<CloudUnlockOutcome> unlock(String reason) async => unlocks.removeAt(0);

  @override
  Future<CloudUnlockOutcome> signInAgain(AccountGateway accounts, AccountProvider provider, String reason) async => signIns.removeAt(0);
}

final class _NoAccounts implements AccountGateway {
  @override
  String? get uid => 'u1';

  @override
  Stream<String?> watchUid() => Stream<String?>.value(uid);

  @override
  Future<String?> signIn(AccountProvider provider) async => uid;

  @override
  Future<void> signOut() async {}

  @override
  AccountProvider? get provider => AccountProvider.apple;

  @override
  Future<bool> deleteAccount() async => true;
}

void main() {
  group('outcome of a refusal', () {
    test('a key that is gone needs a sign-in; a closed prompt does not', () {
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.missing), CloudUnlockOutcome.needsSignIn);
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.cancelled), CloudUnlockOutcome.cancelled);
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.failed), CloudUnlockOutcome.failed);
    });

    test('an unknown device or a mismatched signature needs a sign-in; a spent challenge is a retry', () {
      expect(CloudUnlockGate.outcomeForServer('failed-precondition', 'device not registered'), CloudUnlockOutcome.needsSignIn);
      expect(CloudUnlockGate.outcomeForServer('permission-denied', CloudUnlockGate.signatureRefused), CloudUnlockOutcome.needsSignIn);
      expect(CloudUnlockGate.outcomeForServer('permission-denied', 'used'), CloudUnlockOutcome.failed);
      expect(CloudUnlockGate.outcomeForServer('internal', null), CloudUnlockOutcome.failed);
    });
  });

  group('LockController in cloud mode', () {
    Future<ProviderContainer> containerWith(_ScriptedUnlock server, {Stream<String?>? uid}) async {
      SharedPreferences.setMockInitialValues(<String, Object>{PreferenceKeys.biometricLock: true});
      final SharedPreferences preferences = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          preferencesProvider.overrideWithValue(preferences),
          serverUnlockProvider.overrideWithValue(server),
          accountGatewayProvider.overrideWithValue(_NoAccounts()),
          if (uid != null) accountUidProvider.overrideWith((Ref ref) => uid),
        ],
      );

      addTearDown(container.dispose);

      return container;
    }

    test('a lost key keeps the app locked and switches the screen to sign-in', () async {
      final ProviderContainer container = await containerWith(_ScriptedUnlock(<CloudUnlockOutcome>[CloudUnlockOutcome.needsSignIn], <CloudUnlockOutcome>[]));

      expect(await container.read(lockProvider.notifier).unlock('r'), isFalse);
      expect(container.read(lockProvider).locked, isTrue);
      expect(container.read(lockProvider).needsSignIn, isTrue);
    });

    test('another account keeps asking; the right one unlocks and clears the sign-in state', () async {
      final ProviderContainer container = await containerWith(
        _ScriptedUnlock(<CloudUnlockOutcome>[CloudUnlockOutcome.needsSignIn], <CloudUnlockOutcome>[CloudUnlockOutcome.wrongAccount, CloudUnlockOutcome.unlocked]),
      );
      final LockController lock = container.read(lockProvider.notifier);

      await lock.unlock('r');
      expect(await lock.signInAgain(AccountProvider.apple, 'r'), CloudUnlockOutcome.wrongAccount);
      expect(container.read(lockProvider).needsSignIn, isTrue);
      expect(await lock.signInAgain(AccountProvider.apple, 'r'), CloudUnlockOutcome.unlocked);
      expect(container.read(lockProvider).locked, isFalse);
      expect(container.read(lockProvider).needsSignIn, isFalse);
    });

    test('a session lost under the app locks it and asks for a sign-in', () async {
      final StreamController<String?> uid = StreamController<String?>();
      final ProviderContainer container = await containerWith(
        _ScriptedUnlock(<CloudUnlockOutcome>[CloudUnlockOutcome.unlocked], <CloudUnlockOutcome>[]),
        uid: uid.stream,
      );

      addTearDown(uid.close);
      // The router keeps the lock listened in the app; an unlistened provider is paused.
      container.listen<LockState>(lockProvider, (LockState? _, LockState _) {});
      await container.read(lockProvider.notifier).unlock('r');
      uid.add('u1');
      await Future<void>.delayed(Duration.zero);
      expect(container.read(lockProvider).locked, isFalse);
      uid.add(null);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(lockProvider).locked, isTrue);
      expect(container.read(lockProvider).needsSignIn, isTrue);
    });

    test('an offline unlock opens the app', () async {
      final ProviderContainer container = await containerWith(_ScriptedUnlock(<CloudUnlockOutcome>[CloudUnlockOutcome.unlockedOffline], <CloudUnlockOutcome>[]));

      expect(await container.read(lockProvider.notifier).unlock('r'), isTrue);
      expect(container.read(lockProvider).locked, isFalse);
    });
  });
}
