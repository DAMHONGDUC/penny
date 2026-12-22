import '../../../l10n/app_localizations.dart';
import '../domain/enums/category_enums.dart';

/// A ready-made category the Add category screen offers: one tap fills the name and icon.
final class CategorySuggestion {
  const CategorySuggestion(this.name, this.iconKey);

  final String name;
  final String iconKey;
}

/// Suggestions by kind, in the app's language: narrower names than the default categories, so the two never repeat.
abstract final class CategorySuggestions {
  static List<CategorySuggestion> expense(AppLocalizations l10n) => <CategorySuggestion>[
    CategorySuggestion(l10n.catSuggestBreakfast, 'food'),
    CategorySuggestion(l10n.catSuggestLunch, 'fastfood'),
    CategorySuggestion(l10n.catSuggestDinner, 'restaurant'),
    CategorySuggestion(l10n.catSuggestFruit, 'vegetable'),
    CategorySuggestion(l10n.catSuggestVegetable, 'vegetable'),
    CategorySuggestion(l10n.catSuggestCake, 'cake'),
    CategorySuggestion(l10n.catSuggestIceCream, 'icecream'),
    CategorySuggestion(l10n.catSuggestSmoking, 'smoking'),
    CategorySuggestion(l10n.catSuggestFlight, 'travel'),
    CategorySuggestion(l10n.catSuggestTrain, 'train'),
    CategorySuggestion(l10n.catSuggestCarRental, 'transport'),
    CategorySuggestion(l10n.catSuggestCarWash, 'carwash'),
    CategorySuggestion(l10n.catSuggestBicycle, 'bike'),
    CategorySuggestion(l10n.catSuggestShoes, 'shoes'),
    CategorySuggestion(l10n.catSuggestBag, 'shopping'),
    CategorySuggestion(l10n.catSuggestJewelry, 'gold'),
    CategorySuggestion(l10n.catSuggestWatch, 'watch'),
    CategorySuggestion(l10n.catSuggestToy, 'toys'),
    CategorySuggestion(l10n.catSuggestTuition, 'course'),
    CategorySuggestion(l10n.catSuggestLanguage, 'language'),
    CategorySuggestion(l10n.catSuggestGym, 'sport'),
    CategorySuggestion(l10n.catSuggestSwim, 'swim'),
    CategorySuggestion(l10n.catSuggestYoga, 'yoga'),
    CategorySuggestion(l10n.catSuggestFootball, 'football'),
    CategorySuggestion(l10n.catSuggestMassage, 'beauty'),
    CategorySuggestion(l10n.catSuggestNails, 'cosmetics'),
    CategorySuggestion(l10n.catSuggestVitamin, 'medicine'),
    CategorySuggestion(l10n.catSuggestVet, 'pets'),
    CategorySuggestion(l10n.catSuggestPetFood, 'pets'),
    CategorySuggestion(l10n.catSuggestHousekeeper, 'cleaning'),
    CategorySuggestion(l10n.catSuggestBuilding, 'housing'),
    CategorySuggestion(l10n.catSuggestTelevision, 'tv'),
    CategorySuggestion(l10n.catSuggestGarden, 'garden'),
    CategorySuggestion(l10n.catSuggestCamera, 'camera'),
    CategorySuggestion(l10n.catSuggestHeadphones, 'headphones'),
    CategorySuggestion(l10n.catSuggestCloud, 'cloud'),
    CategorySuggestion(l10n.catSuggestSoftware, 'computer'),
    CategorySuggestion(l10n.catSuggestConcert, 'karaoke'),
    CategorySuggestion(l10n.catSuggestTheater, 'theater'),
    CategorySuggestion(l10n.catSuggestBirthday, 'cake'),
    CategorySuggestion(l10n.catSuggestWedding, 'dating'),
    CategorySuggestion(l10n.catSuggestLuckyMoney, 'gifts'),
    CategorySuggestion(l10n.catSuggestSouvenir, 'gifts'),
    CategorySuggestion(l10n.catSuggestShipping, 'shipping'),
    CategorySuggestion(l10n.catSuggestPrinting, 'printer'),
  ];

  static List<CategorySuggestion> income(AppLocalizations l10n) => <CategorySuggestion>[
    CategorySuggestion(l10n.catSuggestIncomeOnlineShop, 'store'),
    CategorySuggestion(l10n.catSuggestIncomeTetBonus, 'bonus'),
    CategorySuggestion(l10n.catSuggestIncomeProjectBonus, 'bonus'),
    CategorySuggestion(l10n.catSuggestIncomeLuckyMoneyIn, 'gifts'),
    CategorySuggestion(l10n.catSuggestIncomeMealAllowance, 'food'),
    CategorySuggestion(l10n.catSuggestIncomeTravelAllowance, 'transport'),
    CategorySuggestion(l10n.catSuggestIncomeConsulting, 'commission'),
    CategorySuggestion(l10n.catSuggestIncomeDesign, 'stationery'),
    CategorySuggestion(l10n.catSuggestIncomeCoding, 'computer'),
    CategorySuggestion(l10n.catSuggestIncomeWriting, 'book'),
    CategorySuggestion(l10n.catSuggestIncomeTranslation, 'language'),
    CategorySuggestion(l10n.catSuggestIncomePhotography, 'camera'),
    CategorySuggestion(l10n.catSuggestIncomeDriving, 'bike'),
    CategorySuggestion(l10n.catSuggestIncomeCourier, 'shipping'),
    CategorySuggestion(l10n.catSuggestIncomeRoomRent, 'hotel'),
    CategorySuggestion(l10n.catSuggestIncomeSecondHand, 'selling'),
    CategorySuggestion(l10n.catSuggestIncomeTaxRefund, 'tax'),
    CategorySuggestion(l10n.catSuggestIncomeClaim, 'insurance'),
    CategorySuggestion(l10n.catSuggestIncomeCompensation, 'fine'),
    CategorySuggestion(l10n.catSuggestIncomeAffiliate, 'invest'),
    CategorySuggestion(l10n.catSuggestIncomeAds, 'video'),
    CategorySuggestion(l10n.catSuggestIncomeGoldSale, 'gold'),
  ];

  static List<CategorySuggestion> of(AppLocalizations l10n, CategoryKind kind) => kind == CategoryKind.income ? income(l10n) : expense(l10n);
}
