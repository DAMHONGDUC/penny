/// Field names of a `users/{uid}/merchants/{merchantKey}` document: the category a payee was last filed under.
abstract final class MerchantDoc {
  static const String name = 'name';
  static const String lastCategoryId = 'lastCategoryId';
  static const String updatedAt = 'updatedAt';
}
