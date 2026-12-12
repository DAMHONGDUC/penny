import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/firebase/user_store.dart';
import '../../core/logging/app_logger.dart';
import '../storage_mode/providers.dart';
import 'data/cloud_merchant_repository.dart';
import 'data/local_merchant_repository.dart';
import 'domain/merchant_repository.dart';
import 'domain/viet_qr.dart';

final Provider<MerchantRepository> merchantRepositoryProvider = Provider<MerchantRepository>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? LocalMerchantRepository(ref.watch(databaseProvider)) : CloudMerchantRepository(store);
});

/// The pending payment whose bank app was just opened; asked about once Penny is back.
final NotifierProvider<PendingPromptController, String?> pendingPromptProvider = NotifierProvider<PendingPromptController, String?>(PendingPromptController.new);

final class PendingPromptController extends Notifier<String?> {
  @override
  String? build() => null;

  void ask(String transactionId) => state = transactionId;

  void clear() => state = null;
}

/// Debug builds only: every scan succeeds with [MockScan.payload]. Always off in a release build, whatever was saved.
final NotifierProvider<MockScanController, bool> mockScanProvider = NotifierProvider<MockScanController, bool>(MockScanController.new);

final class MockScanController extends Notifier<bool> {
  @override
  bool build() => !kReleaseMode && (ref.read(preferencesProvider).getBool(PreferenceKeys.mockScan) ?? false);

  Future<void> set(bool on) async {
    state = on;
    try {
      await ref.read(preferencesProvider).setBool(PreferenceKeys.mockScan, on);
      AppLogger.info(LogFlow.qr, 'mock scan', <String, Object?>{'on': on});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.qr, 'mock scan not saved', error, stackTrace, <String, Object?>{'on': on});
    }
  }
}

/// The sample code a mock scan returns: a named payee with an amount, and no one-time reference, so it can become a fixed bill.
abstract final class MockScan {
  static final String payload = VietQrCodec.encode(
    bankBin: '970436',
    accountNumber: '1023456789',
    accountName: 'NGUYEN VAN AN',
    amount: 150000,
    purpose: 'Thanh toan don hang',
  );
}
