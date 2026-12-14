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

/// The default set from PLAN.md §3: 16 expense, 5 income. The first nine expense ones fill the grid; the rest sit behind "Khác".
final class DefaultCategories {
  static const String travelId = 'travel';
  static const String healthId = 'health';
  static const String otherId = 'other';
  static const String otherIncomeId = 'other_income';
  static const String sportId = 'sport';
  static const String freelanceId = 'freelance';

  /// Stocks, gold, funds: kept out of spending like Tiết kiệm, with a goal of its own.
  static const String investId = 'invest';

  static const List<DefaultCategory> all = <DefaultCategory>[
    DefaultCategory('food', 'Ăn uống', 'food', CategoryKind.expense),
    DefaultCategory('transport', 'Di chuyển', 'transport', CategoryKind.expense),
    DefaultCategory('shopping', 'Mua sắm', 'shopping', CategoryKind.expense),
    DefaultCategory('housing', 'Nhà cửa', 'housing', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('bills', 'Hoá đơn', 'bills', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory(travelId, 'Du lịch', 'travel', CategoryKind.expense),
    DefaultCategory('entertainment', 'Giải trí', 'entertainment', CategoryKind.expense),
    DefaultCategory('dating', 'Hẹn hò', 'dating', CategoryKind.expense),
    DefaultCategory('education', 'Học tập', 'education', CategoryKind.expense),
    DefaultCategory('gifts', 'Hiếu hỉ', 'gifts', CategoryKind.expense),
    DefaultCategory(healthId, 'Sức khoẻ', 'health', CategoryKind.expense),
    DefaultCategory(sportId, 'Thể thao', 'sport', CategoryKind.expense),
    DefaultCategory('savings', 'Tiết kiệm', 'savings', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory(investId, 'Đầu tư', 'stock', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory('card_payment', 'Trả nợ thẻ', 'card', CategoryKind.expense, role: CategoryRole.cardPayment, inDailyBudget: false),
    DefaultCategory(otherId, 'Khác', 'other', CategoryKind.expense),
    DefaultCategory('salary', 'Lương', 'salary', CategoryKind.income),
    DefaultCategory('bonus', 'Thưởng', 'bonus', CategoryKind.income),
    DefaultCategory('selling', 'Bán đồ', 'selling', CategoryKind.income),
    DefaultCategory(freelanceId, 'Freelancer', 'freelance', CategoryKind.income),
    DefaultCategory(otherIncomeId, 'Khác', 'other', CategoryKind.income),
  ];
}
