import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';

/// Remembers the category used for each payee, the local stand-in for `merchants/{bin_account}`.
final class LocalMerchantRepository {
  const LocalMerchantRepository(this._db);

  final AppDatabase _db;

  Future<MerchantCategoryRow?> lookup(String merchantKey) =>
      (_db.select(_db.merchantCategories)..where(($MerchantCategoriesTable m) => m.merchantKey.equals(merchantKey))).getSingleOrNull();

  Future<void> remember(String merchantKey, {required String categoryId, required String displayName}) async {
    try {
      await _db.into(_db.merchantCategories).insertOnConflictUpdate(
            MerchantCategoriesCompanion.insert(
              merchantKey: merchantKey,
              categoryId: categoryId,
              displayName: Value<String>(displayName),
              updatedAt: DateTime.now(),
            ),
          );
      AppLogger.info(LogFlow.qr, 'remember payee', <String, Object?>{'merchant': merchantKey, 'category': categoryId});
    } catch (error, stackTrace) {
      // A lost suggestion is not worth failing the payment over.
      AppLogger.error(LogFlow.qr, 'remember payee failed', error, stackTrace, <String, Object?>{'merchant': merchantKey});
    }
  }
}
