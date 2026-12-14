import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/notifications/providers.dart';
import 'data/bill_reminder_service.dart';
import 'data/repositories/local_saved_qr_repository.dart';
import 'domain/saved_qr.dart';
import 'domain/saved_qr_repository.dart';

final Provider<SavedQrRepository> savedQrRepositoryProvider = Provider<SavedQrRepository>((Ref ref) => LocalSavedQrRepository(ref.watch(databaseProvider)));

final StreamProvider<List<SavedQr>> savedQrsProvider = StreamProvider<List<SavedQr>>((Ref ref) => ref.watch(savedQrRepositoryProvider).watchAll());

final Provider<BillReminderService> billReminderServiceProvider =
    Provider<BillReminderService>((Ref ref) => BillReminderService(ref.watch(savedQrRepositoryProvider), ref.watch(notificationGatewayProvider)));
