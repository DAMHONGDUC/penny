import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';

/// Whether the Apple Pay shortcut is set up: true once it has opened Penny with a payment.
/// The app cannot read Shortcuts, so the first real link is the only proof.
final NotifierProvider<ApplePayReadyController, bool> applePayReadyProvider = NotifierProvider<ApplePayReadyController, bool>(ApplePayReadyController.new);

final class ApplePayReadyController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesProvider).getBool(PreferenceKeys.applePayReady) ?? false;

  Future<void> markReady() async {
    if (state) return;
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.applePayReady, true);
      state = true;
      AppLogger.info(LogFlow.settings, 'applePay/setUp', 'Apple Pay shortcut marked as set up');
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.settings, 'applePay/setUp', 'could not save the Apple Pay setup', error, stackTrace);
    }
  }
}
