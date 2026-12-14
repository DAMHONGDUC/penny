import '../../../core/l10n/seed_l10n.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/enums/category_enums.dart';

/// One seeded category; ids are fixed so every device and every month agree.
final class DefaultCategory {
  const DefaultCategory(this.id, this.name, this.iconKey, this.kind, {this.role = CategoryRole.spending, this.inDailyBudget = true});

  final String id;
  final String name;
  final String iconKey;
  final CategoryKind kind;
  final CategoryRole role;
  final bool inDailyBudget;
}

/// The default set from PLAN.md §3: 16 expense, 5 income. The first nine expense ones fill the grid; the rest sit behind Other.
final class DefaultCategories {
  static const String travelId = 'travel';
  static const String healthId = 'health';
  static const String otherId = 'other';
  static const String otherIncomeId = 'other_income';
  static const String sportId = 'sport';
  static const String freelanceId = 'freelance';

  /// Stocks, gold, funds: kept out of spending like Savings, with a goal of its own.
  static const String investId = 'invest';

  static final List<DefaultCategory> all = _build(SeedL10n.text);

  static List<DefaultCategory> _build(AppLocalizations l10n) => <DefaultCategory>[
    DefaultCategory('food', l10n.seedCategoryFood, 'food', CategoryKind.expense),
    DefaultCategory('transport', l10n.seedCategoryTransport, 'transport', CategoryKind.expense),
    DefaultCategory('shopping', l10n.seedCategoryShopping, 'shopping', CategoryKind.expense),
    DefaultCategory('housing', l10n.seedCategoryHousing, 'housing', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('bills', l10n.seedCategoryBills, 'bills', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory(travelId, l10n.seedCategoryTravel, 'travel', CategoryKind.expense),
    DefaultCategory('entertainment', l10n.seedCategoryEntertainment, 'entertainment', CategoryKind.expense),
    DefaultCategory('dating', l10n.seedCategoryDating, 'dating', CategoryKind.expense),
    DefaultCategory('education', l10n.seedCategoryEducation, 'education', CategoryKind.expense),
    DefaultCategory('gifts', l10n.seedCategoryGifts, 'gifts', CategoryKind.expense),
    DefaultCategory(healthId, l10n.seedCategoryHealth, 'health', CategoryKind.expense),
    DefaultCategory(sportId, l10n.seedCategorySport, 'sport', CategoryKind.expense),
    DefaultCategory('savings', l10n.seedCategorySavings, 'savings', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory(investId, l10n.seedCategoryInvest, 'stock', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory('card_payment', l10n.seedCategoryCardPayment, 'card', CategoryKind.expense, role: CategoryRole.cardPayment, inDailyBudget: false),
    DefaultCategory(otherId, l10n.seedCategoryOther, 'other', CategoryKind.expense),
    DefaultCategory('salary', l10n.seedCategorySalary, 'salary', CategoryKind.income),
    DefaultCategory('bonus', l10n.seedCategoryBonus, 'bonus', CategoryKind.income),
    DefaultCategory('selling', l10n.seedCategorySelling, 'selling', CategoryKind.income),
    DefaultCategory(freelanceId, l10n.seedCategoryFreelance, 'freelance', CategoryKind.income),
    DefaultCategory(otherIncomeId, l10n.seedCategoryOtherIncome, 'other', CategoryKind.income),
  ];
}
