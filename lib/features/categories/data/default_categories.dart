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

  /// Starts in the Secondary section.
  bool get secondary => DefaultCategories.isSecondary(id);
}

/// The default set from PLAN.md §3: 69 expense, 27 income. The first nine expense ones fill the grid; the rest sit behind Other.
final class DefaultCategories {
  static const String travelId = 'travel';
  static const String healthId = 'health';
  static const String otherId = 'other';
  static const String otherIncomeId = 'other_income';

  /// The catch-all of each kind ("Unknown"): a new transaction starts on it until a better pick is known.
  static const List<String> catchAllIds = <String>[otherId, otherIncomeId];

  static String catchAllOf(CategoryKind kind) => kind == CategoryKind.income ? otherIncomeId : otherId;
  static const String sportId = 'sport';
  static const String freelanceId = 'freelance';

  /// Stocks, gold, funds: kept out of spending like Savings, with a goal of its own.
  static const String investId = 'invest';

  /// Joined in v21, each before Other: AI tools first, then everyday ones.
  static const String aiId = 'ai';
  static const List<String> addedV21 = <String>[aiId, 'coffee', 'beauty', 'pets', 'kids'];

  /// Joined in v25: a much wider set of both kinds. Income ids are prefixed, since some names exist on both sides.
  static const List<String> addedV25 = <String>[
    'restaurant', 'grocery', 'delivery', 'snack', 'tea', 'beer', 'fuel', 'parking',
    'taxi', 'bus', 'car_care', 'toll', 'clothes', 'cosmetics', 'haircut', 'electronics',
    'furniture', 'household', 'rent', 'electric', 'water', 'gas', 'internet', 'phone',
    'repair', 'laundry', 'medicine', 'hospital', 'dentist', 'insurance', 'movie', 'music',
    'game', 'book', 'karaoke', 'party', 'hotel', 'subscription', 'flower', 'baby',
    'parents', 'charity', 'temple', 'course', 'stationery', 'tax', 'loan', 'fee',
    'fine', 'income_interest', 'income_dividend', 'income_invest', 'income_business', 'income_rent', 'income_side_job', 'income_overtime',
    'income_commission', 'income_tip', 'income_teaching', 'income_content', 'income_royalty', 'income_allowance', 'income_pension', 'income_scholarship',
    'income_family', 'income_gift', 'income_prize', 'income_refund', 'income_cashback', 'income_debt_back', 'income_crypto',
  ];

  /// The wider v25 set starts in the Secondary section; the everyday ones, and any the user makes, start in Main.
  static bool isSecondary(String id) => addedV25.contains(id);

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
    DefaultCategory(aiId, l10n.seedCategoryAi, 'ai', CategoryKind.expense),
    DefaultCategory('coffee', l10n.seedCategoryCoffee, 'coffee', CategoryKind.expense),
    DefaultCategory('beauty', l10n.seedCategoryBeauty, 'beauty', CategoryKind.expense),
    DefaultCategory('pets', l10n.seedCategoryPets, 'pets', CategoryKind.expense),
    DefaultCategory('kids', l10n.seedCategoryKids, 'kids', CategoryKind.expense),
    DefaultCategory('restaurant', l10n.seedCategoryRestaurant, 'restaurant', CategoryKind.expense),
    DefaultCategory('grocery', l10n.seedCategoryGrocery, 'grocery', CategoryKind.expense),
    DefaultCategory('delivery', l10n.seedCategoryDelivery, 'delivery', CategoryKind.expense),
    DefaultCategory('snack', l10n.seedCategorySnack, 'fastfood', CategoryKind.expense),
    DefaultCategory('tea', l10n.seedCategoryTea, 'tea', CategoryKind.expense),
    DefaultCategory('beer', l10n.seedCategoryBeer, 'beer', CategoryKind.expense),
    DefaultCategory('fuel', l10n.seedCategoryFuel, 'fuel', CategoryKind.expense),
    DefaultCategory('parking', l10n.seedCategoryParking, 'parking', CategoryKind.expense),
    DefaultCategory('taxi', l10n.seedCategoryTaxi, 'taxi', CategoryKind.expense),
    DefaultCategory('bus', l10n.seedCategoryBus, 'bus', CategoryKind.expense),
    DefaultCategory('car_care', l10n.seedCategoryCarCare, 'carwash', CategoryKind.expense),
    DefaultCategory('toll', l10n.seedCategoryToll, 'toll', CategoryKind.expense),
    DefaultCategory('clothes', l10n.seedCategoryClothes, 'clothes', CategoryKind.expense),
    DefaultCategory('cosmetics', l10n.seedCategoryCosmetics, 'cosmetics', CategoryKind.expense),
    DefaultCategory('haircut', l10n.seedCategoryHaircut, 'haircut', CategoryKind.expense),
    DefaultCategory('electronics', l10n.seedCategoryElectronics, 'computer', CategoryKind.expense),
    DefaultCategory('furniture', l10n.seedCategoryFurniture, 'furniture', CategoryKind.expense),
    DefaultCategory('household', l10n.seedCategoryHousehold, 'kitchen', CategoryKind.expense),
    DefaultCategory('rent', l10n.seedCategoryRent, 'rent', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('electric', l10n.seedCategoryElectric, 'electric', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('water', l10n.seedCategoryWater, 'water', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('gas', l10n.seedCategoryGas, 'gas', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('internet', l10n.seedCategoryInternet, 'internet', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('phone', l10n.seedCategoryPhone, 'phone', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('repair', l10n.seedCategoryRepair, 'repair', CategoryKind.expense),
    DefaultCategory('laundry', l10n.seedCategoryLaundry, 'laundry', CategoryKind.expense),
    DefaultCategory('medicine', l10n.seedCategoryMedicine, 'medicine', CategoryKind.expense),
    DefaultCategory('hospital', l10n.seedCategoryHospital, 'hospital', CategoryKind.expense),
    DefaultCategory('dentist', l10n.seedCategoryDentist, 'dentist', CategoryKind.expense),
    DefaultCategory('insurance', l10n.seedCategoryInsurance, 'insurance', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('movie', l10n.seedCategoryMovie, 'movie', CategoryKind.expense),
    DefaultCategory('music', l10n.seedCategoryMusic, 'music', CategoryKind.expense),
    DefaultCategory('game', l10n.seedCategoryGame, 'game', CategoryKind.expense),
    DefaultCategory('book', l10n.seedCategoryBook, 'book', CategoryKind.expense),
    DefaultCategory('karaoke', l10n.seedCategoryKaraoke, 'karaoke', CategoryKind.expense),
    DefaultCategory('party', l10n.seedCategoryParty, 'party', CategoryKind.expense),
    DefaultCategory('hotel', l10n.seedCategoryHotel, 'hotel', CategoryKind.expense),
    DefaultCategory('subscription', l10n.seedCategorySubscription, 'subscription', CategoryKind.expense),
    DefaultCategory('flower', l10n.seedCategoryFlower, 'flower', CategoryKind.expense),
    DefaultCategory('baby', l10n.seedCategoryBaby, 'baby', CategoryKind.expense),
    DefaultCategory('parents', l10n.seedCategoryParents, 'elder', CategoryKind.expense),
    DefaultCategory('charity', l10n.seedCategoryCharity, 'charity', CategoryKind.expense),
    DefaultCategory('temple', l10n.seedCategoryTemple, 'temple', CategoryKind.expense),
    DefaultCategory('course', l10n.seedCategoryCourse, 'course', CategoryKind.expense),
    DefaultCategory('stationery', l10n.seedCategoryStationery, 'stationery', CategoryKind.expense),
    DefaultCategory('tax', l10n.seedCategoryTax, 'tax', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('loan', l10n.seedCategoryLoan, 'loan', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('fee', l10n.seedCategoryFee, 'fee', CategoryKind.expense),
    DefaultCategory('fine', l10n.seedCategoryFine, 'fine', CategoryKind.expense),
    DefaultCategory('savings', l10n.seedCategorySavings, 'savings', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory(investId, l10n.seedCategoryInvest, 'stock', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory(otherId, l10n.seedCategoryOther, 'other', CategoryKind.expense),
    DefaultCategory('salary', l10n.seedCategorySalary, 'salary', CategoryKind.income),
    DefaultCategory('bonus', l10n.seedCategoryBonus, 'bonus', CategoryKind.income),
    DefaultCategory('selling', l10n.seedCategorySelling, 'selling', CategoryKind.income),
    DefaultCategory(freelanceId, l10n.seedCategoryFreelance, 'freelance', CategoryKind.income),
    DefaultCategory('income_interest', l10n.seedIncomeInterest, 'interest', CategoryKind.income),
    DefaultCategory('income_dividend', l10n.seedIncomeDividend, 'stock', CategoryKind.income),
    DefaultCategory('income_invest', l10n.seedIncomeInvest, 'invest', CategoryKind.income),
    DefaultCategory('income_business', l10n.seedIncomeBusiness, 'store', CategoryKind.income),
    DefaultCategory('income_rent', l10n.seedIncomeRent, 'rent', CategoryKind.income),
    DefaultCategory('income_side_job', l10n.seedIncomeSideJob, 'work', CategoryKind.income),
    DefaultCategory('income_overtime', l10n.seedIncomeOvertime, 'overtime', CategoryKind.income),
    DefaultCategory('income_commission', l10n.seedIncomeCommission, 'commission', CategoryKind.income),
    DefaultCategory('income_tip', l10n.seedIncomeTip, 'tip', CategoryKind.income),
    DefaultCategory('income_teaching', l10n.seedIncomeTeaching, 'teaching', CategoryKind.income),
    DefaultCategory('income_content', l10n.seedIncomeContent, 'video', CategoryKind.income),
    DefaultCategory('income_royalty', l10n.seedIncomeRoyalty, 'copyright', CategoryKind.income),
    DefaultCategory('income_allowance', l10n.seedIncomeAllowance, 'allowance', CategoryKind.income),
    DefaultCategory('income_pension', l10n.seedIncomePension, 'elder', CategoryKind.income),
    DefaultCategory('income_scholarship', l10n.seedIncomeScholarship, 'course', CategoryKind.income),
    DefaultCategory('income_family', l10n.seedIncomeFamily, 'kids', CategoryKind.income),
    DefaultCategory('income_gift', l10n.seedIncomeGift, 'gifts', CategoryKind.income),
    DefaultCategory('income_prize', l10n.seedIncomePrize, 'prize', CategoryKind.income),
    DefaultCategory('income_refund', l10n.seedIncomeRefund, 'refund', CategoryKind.income),
    DefaultCategory('income_cashback', l10n.seedIncomeCashback, 'card', CategoryKind.income),
    DefaultCategory('income_debt_back', l10n.seedIncomeDebtBack, 'loan', CategoryKind.income),
    DefaultCategory('income_crypto', l10n.seedIncomeCrypto, 'crypto', CategoryKind.income),
    DefaultCategory(otherIncomeId, l10n.seedCategoryOtherIncome, 'other', CategoryKind.income),
  ];
}
