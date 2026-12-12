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

/// The default set from PLAN.md §3: 13 expense, 4 income.
final class DefaultCategories {
  static const List<DefaultCategory> all = <DefaultCategory>[
    DefaultCategory('food', 'Ăn uống', 'food', CategoryKind.expense),
    DefaultCategory('transport', 'Di chuyển', 'transport', CategoryKind.expense),
    DefaultCategory('shopping', 'Mua sắm', 'shopping', CategoryKind.expense),
    DefaultCategory('housing', 'Nhà cửa', 'housing', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('bills', 'Hoá đơn', 'bills', CategoryKind.expense, inDailyBudget: false),
    DefaultCategory('health', 'Sức khoẻ', 'health', CategoryKind.expense),
    DefaultCategory('entertainment', 'Giải trí', 'entertainment', CategoryKind.expense),
    DefaultCategory('dating', 'Hẹn hò', 'dating', CategoryKind.expense),
    DefaultCategory('education', 'Học tập', 'education', CategoryKind.expense),
    DefaultCategory('gifts', 'Hiếu hỉ', 'gifts', CategoryKind.expense),
    DefaultCategory('savings', 'Tiết kiệm', 'savings', CategoryKind.expense, role: CategoryRole.savings, inDailyBudget: false),
    DefaultCategory('card_payment', 'Trả nợ thẻ', 'card', CategoryKind.expense, role: CategoryRole.cardPayment, inDailyBudget: false),
    DefaultCategory('other', 'Khác', 'other', CategoryKind.expense),
    DefaultCategory('salary', 'Lương', 'salary', CategoryKind.income),
    DefaultCategory('bonus', 'Thưởng', 'bonus', CategoryKind.income),
    DefaultCategory('selling', 'Bán đồ', 'selling', CategoryKind.income),
    DefaultCategory('other_income', 'Khác', 'other', CategoryKind.income),
  ];
}
