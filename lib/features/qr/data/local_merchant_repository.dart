import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/merchant_repository.dart';

/// Remembers the category used for each payee, the local stand-in for `merchants/{bin_account}`.
final class LocalMerchantRepository implements MerchantRepository {
  const LocalMerchantRepository(this._db);

  final AppDatabase _db;

  @override
  Future<RememberedPayee?> lookup(String merchantKey) async {
    final MerchantCategoryRow? row =
        await (_db.select(_db.merchantCategories)..where(($MerchantCategoriesTable m) => m.merchantKey.equals(merchantKey))).getSingleOrNull();

    return row == null ? null : RememberedPayee(categoryId: row.categoryId, displayName: row.displayName);
  }

  @override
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
      AppLogger.info(LogFlow.qr, 'payee/remember', 'category remembered for this payee', <String, Object?>{'merchant': merchantKey, 'category': categoryId});
    } catch (error, stackTrace) {
      // A lost suggestion is not worth failing the payment over.
      AppLogger.error(LogFlow.qr, 'payee/remember', 'could not remember the category for this payee', error, stackTrace, <String, Object?>{'merchant': merchantKey});
    }
  }
}
