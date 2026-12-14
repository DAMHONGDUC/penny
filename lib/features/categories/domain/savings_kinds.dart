/// Which categories are Savings and which are Investing: the default category, or any with its icon. Only these
/// feed the savings and investing goals, and the balance card shows them apart.
abstract final class SavingsKinds {
  static const String savingsKey = 'savings';
  static const String investKey = 'invest';
  static const String stockIcon = 'stock';

  static bool isSavings(String categoryId, String iconKey) => categoryId == savingsKey || iconKey == savingsKey;

  static bool isInvest(String categoryId, String iconKey) => categoryId == investKey || iconKey == investKey || iconKey == stockIcon;
}
