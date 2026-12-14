import '../../../l10n/app_localizations.dart';
import '../domain/enums/category_enums.dart';

/// A ready-made category the Add category screen offers: one tap fills the name and icon.
final class CategorySuggestion {
  const CategorySuggestion(this.name, this.iconKey);

  final String name;
  final String iconKey;
}

/// Suggestions by kind, in the app's language; ones the month already has are left out.
abstract final class CategorySuggestions {
  static List<CategorySuggestion> expense(AppLocalizations l10n) => <CategorySuggestion>[
    CategorySuggestion(l10n.catSuggestCoffee, 'coffee'),
    CategorySuggestion(l10n.catSuggestRestaurant, 'restaurant'),
    CategorySuggestion(l10n.catSuggestGrocery, 'grocery'),
    CategorySuggestion(l10n.catSuggestFuel, 'fuel'),
    CategorySuggestion(l10n.catSuggestParking, 'parking'),
    CategorySuggestion(l10n.catSuggestTaxi, 'taxi'),
    CategorySuggestion(l10n.catSuggestClothes, 'clothes'),
    CategorySuggestion(l10n.catSuggestCosmetics, 'cosmetics'),
    CategorySuggestion(l10n.catSuggestHaircut, 'haircut'),
    CategorySuggestion(l10n.catSuggestMedicine, 'medicine'),
    CategorySuggestion(l10n.catSuggestHospital, 'hospital'),
    CategorySuggestion(l10n.catSuggestInsurance, 'insurance'),
    CategorySuggestion(l10n.catSuggestInternet, 'internet'),
    CategorySuggestion(l10n.catSuggestElectric, 'electric'),
    CategorySuggestion(l10n.catSuggestWater, 'water'),
    CategorySuggestion(l10n.catSuggestPhone, 'phone'),
    CategorySuggestion(l10n.catSuggestRepair, 'repair'),
    CategorySuggestion(l10n.catSuggestFurniture, 'furniture'),
    CategorySuggestion(l10n.catSuggestLaundry, 'laundry'),
    CategorySuggestion(l10n.catSuggestMovie, 'movie'),
    CategorySuggestion(l10n.catSuggestMusic, 'music'),
    CategorySuggestion(l10n.catSuggestGame, 'game'),
    CategorySuggestion(l10n.catSuggestBook, 'book'),
    CategorySuggestion(l10n.catSuggestCourse, 'course'),
    CategorySuggestion(l10n.catSuggestSport, 'sport'),
    CategorySuggestion(l10n.catSuggestPets, 'pets'),
    CategorySuggestion(l10n.catSuggestKids, 'kids'),
    CategorySuggestion(l10n.catSuggestCharity, 'charity'),
    CategorySuggestion(l10n.catSuggestParty, 'party'),
    CategorySuggestion(l10n.catSuggestSubscription, 'subscription'),
    CategorySuggestion(l10n.catSuggestHotel, 'hotel'),
    CategorySuggestion(l10n.catSuggestBeer, 'beer'),
    CategorySuggestion(l10n.catSuggestTea, 'tea'),
    CategorySuggestion(l10n.catSuggestTax, 'tax'),
    CategorySuggestion(l10n.catSuggestLoan, 'loan'),
    CategorySuggestion(l10n.catSuggestInvest, 'invest'),
    CategorySuggestion(l10n.catSuggestStock, 'stock'),
    CategorySuggestion(l10n.catSuggestGold, 'gold'),
    CategorySuggestion(l10n.catSuggestFlower, 'flower'),
  ];

  static List<CategorySuggestion> income(AppLocalizations l10n) => <CategorySuggestion>[
    CategorySuggestion(l10n.catSuggestIncomeInterest, 'interest'),
    CategorySuggestion(l10n.catSuggestIncomeStock, 'stock'),
    CategorySuggestion(l10n.catSuggestIncomeFreelance, 'freelance'),
    CategorySuggestion(l10n.catSuggestIncomeRent, 'rent'),
    CategorySuggestion(l10n.catSuggestIncomeRefund, 'refund'),
    CategorySuggestion(l10n.catSuggestIncomeAllowance, 'allowance'),
    CategorySuggestion(l10n.catSuggestIncomeGifts, 'gifts'),
    CategorySuggestion(l10n.catSuggestIncomeInvest, 'invest'),
    CategorySuggestion(l10n.catSuggestIncomeWork, 'work'),
  ];

  static List<CategorySuggestion> of(AppLocalizations l10n, CategoryKind kind) => kind == CategoryKind.income ? income(l10n) : expense(l10n);
}
