import '../../../core/firebase/cloud_write.dart';
import '../../../core/firebase/user_store.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/merchant_repository.dart';

/// `merchants/{bin_account}` in Firestore (cloud mode), field names from PLAN.md §3.
final class CloudMerchantRepository implements MerchantRepository {
  const CloudMerchantRepository(this._store);

  static const String name = 'name';
  static const String lastCategoryId = 'lastCategoryId';
  static const String updatedAt = 'updatedAt';

  final UserStore _store;

  @override
  Future<RememberedPayee?> lookup(String merchantKey) async {
    try {
      final Map<String, Object?>? data = (await _store.merchants.doc(merchantKey).get()).data();
      final String? categoryId = data?[lastCategoryId] as String?;

      return categoryId == null ? null : RememberedPayee(categoryId: categoryId, displayName: data?[name] as String? ?? '');
    } catch (error, stackTrace) {
      // Offline with nothing cached: no suggestion, the user picks.
      AppLogger.error(LogFlow.qr, 'lookup payee failed', error, stackTrace, <String, Object?>{'merchant': merchantKey});

      return null;
    }
  }

  @override
  Future<void> remember(String merchantKey, {required String categoryId, required String displayName}) async => CloudWrite.send(
        LogFlow.qr,
        'remember payee',
        () => _store.merchants.doc(merchantKey).set(<String, Object?>{name: displayName, lastCategoryId: categoryId, updatedAt: CloudTime.write(DateTime.now())}),
        <String, Object?>{'merchant': merchantKey, 'category': categoryId},
      );
}
