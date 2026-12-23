import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/platform/secure_enclave.dart';
import 'package:penny/features/sync/data/cloud_unlock_gate.dart';
import 'package:penny/features/sync/domain/cloud_unlock_outcome.dart';

void main() {
  group('outcome of a refusal', () {
    test('a key that is gone needs a sign-in; a closed prompt does not', () {
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.missing), CloudUnlockOutcome.needsSignIn);
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.cancelled), CloudUnlockOutcome.cancelled);
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.failed), CloudUnlockOutcome.failed);
      expect(CloudUnlockGate.outcomeForKey(SecureEnclaveFailure.notEnrolled), CloudUnlockOutcome.failed);
    });

    test('an unknown device or a mismatched signature needs a sign-in; a spent challenge is a retry', () {
      expect(CloudUnlockGate.outcomeForServer('failed-precondition', 'device not registered'), CloudUnlockOutcome.needsSignIn);
      expect(CloudUnlockGate.outcomeForServer('permission-denied', CloudUnlockGate.signatureRefused), CloudUnlockOutcome.needsSignIn);
      expect(CloudUnlockGate.outcomeForServer('permission-denied', 'used'), CloudUnlockOutcome.failed);
      expect(CloudUnlockGate.outcomeForServer('internal', null), CloudUnlockOutcome.failed);
    });
  });
}
