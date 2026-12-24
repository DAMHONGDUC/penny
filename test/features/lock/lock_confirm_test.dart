import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/bootstrap/core_providers.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/features/lock/domain/biometric_gate.dart';
import 'package:penny/features/lock/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _Gate implements BiometricGate {
  _Gate({required this.answer});

  final bool answer;
  int asked = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> confirm(String reason) async {
    asked++;

    return answer;
  }
}

void main() {
  Future<LockController> lock(_Gate gate, {bool? enabled}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{PreferenceKeys.biometricLock: ?enabled});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final ProviderContainer container = ProviderContainer(overrides: [preferencesProvider.overrideWithValue(preferences), biometricGateProvider.overrideWithValue(gate)]);

    addTearDown(container.dispose);

    return container.read(lockProvider.notifier);
  }

  test('a lock that was never turned on, or is off, never asks for Face ID', () async {
    for (final bool? enabled in <bool?>[null, false]) {
      final _Gate gate = _Gate(answer: false);
      final LockController controller = await lock(gate, enabled: enabled);

      expect(await controller.confirmIfEnabled('reason'), isTrue);
      expect(await controller.confirmIfEnabled(null), isTrue);
      expect(gate.asked, 0);
    }
  });

  test('a lock that is on asks, and refuses when nobody can answer', () async {
    for (final bool answer in <bool>[true, false]) {
      final _Gate gate = _Gate(answer: answer);
      final LockController controller = await lock(gate, enabled: true);

      expect(await controller.confirmIfEnabled(null), isFalse);
      expect(gate.asked, 0);
      expect(await controller.confirmIfEnabled('reason'), answer);
      expect(gate.asked, 1);
    }
  });
}
