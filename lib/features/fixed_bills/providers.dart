import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/firebase/user_store.dart';
import '../../core/notifications/providers.dart';
import '../storage_mode/providers.dart';
import 'data/bill_reminder_service.dart';
import 'data/repositories/cloud_saved_qr_repository.dart';
import 'data/repositories/local_saved_qr_repository.dart';
import 'domain/saved_qr.dart';
import 'domain/saved_qr_repository.dart';

final Provider<SavedQrRepository> savedQrRepositoryProvider = Provider<SavedQrRepository>((Ref ref) {
  final UserStore? store = ref.watch(cloudStoreProvider);

  return store == null ? LocalSavedQrRepository(ref.watch(databaseProvider)) : CloudSavedQrRepository(store);
});

final StreamProvider<List<SavedQr>> savedQrsProvider = StreamProvider<List<SavedQr>>((Ref ref) => ref.watch(savedQrRepositoryProvider).watchAll());

final Provider<BillReminderService> billReminderServiceProvider =
    Provider<BillReminderService>((Ref ref) => BillReminderService(ref.watch(savedQrRepositoryProvider), ref.watch(notificationGatewayProvider)));
