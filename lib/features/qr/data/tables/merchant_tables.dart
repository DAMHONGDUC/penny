import 'package:drift/drift.dart';

/// The category last used for a payee, keyed by bank BIN and account (`970436_0123456789`).
@DataClassName('MerchantCategoryRow')
class MerchantCategories extends Table {
  TextColumn get merchantKey => text()();
  TextColumn get categoryId => text()();
  TextColumn get displayName => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{merchantKey};
}
