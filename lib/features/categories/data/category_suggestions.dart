import '../domain/enums/category_enums.dart';

/// A ready-made category the Add category screen offers: one tap fills the name and icon.
final class CategorySuggestion {
  const CategorySuggestion(this.name, this.iconKey);

  final String name;
  final String iconKey;
}

/// Suggestions by kind, in Vietnamese like the default set (`DefaultCategories`); ones the month already has are left out.
abstract final class CategorySuggestions {
  static const List<CategorySuggestion> expense = <CategorySuggestion>[
    CategorySuggestion('Cà phê', 'coffee'),
    CategorySuggestion('Nhà hàng', 'restaurant'),
    CategorySuggestion('Đi chợ', 'grocery'),
    CategorySuggestion('Xăng xe', 'fuel'),
    CategorySuggestion('Gửi xe', 'parking'),
    CategorySuggestion('Taxi', 'taxi'),
    CategorySuggestion('Quần áo', 'clothes'),
    CategorySuggestion('Làm đẹp', 'cosmetics'),
    CategorySuggestion('Cắt tóc', 'haircut'),
    CategorySuggestion('Thuốc men', 'medicine'),
    CategorySuggestion('Khám bệnh', 'hospital'),
    CategorySuggestion('Bảo hiểm', 'insurance'),
    CategorySuggestion('Internet', 'internet'),
    CategorySuggestion('Điện', 'electric'),
    CategorySuggestion('Nước', 'water'),
    CategorySuggestion('Điện thoại', 'phone'),
    CategorySuggestion('Sửa chữa', 'repair'),
    CategorySuggestion('Nội thất', 'furniture'),
    CategorySuggestion('Giặt ủi', 'laundry'),
    CategorySuggestion('Phim ảnh', 'movie'),
    CategorySuggestion('Âm nhạc', 'music'),
    CategorySuggestion('Game', 'game'),
    CategorySuggestion('Sách', 'book'),
    CategorySuggestion('Khoá học', 'course'),
    CategorySuggestion('Thể thao', 'sport'),
    CategorySuggestion('Thú cưng', 'pets'),
    CategorySuggestion('Con cái', 'kids'),
    CategorySuggestion('Từ thiện', 'charity'),
    CategorySuggestion('Tiệc tùng', 'party'),
    CategorySuggestion('Đăng ký dịch vụ', 'subscription'),
    CategorySuggestion('Khách sạn', 'hotel'),
    CategorySuggestion('Bia rượu', 'beer'),
    CategorySuggestion('Trà sữa', 'tea'),
    CategorySuggestion('Thuế', 'tax'),
    CategorySuggestion('Trả nợ', 'loan'),
    CategorySuggestion('Đầu tư', 'invest'),
    CategorySuggestion('Chứng khoán', 'stock'),
    CategorySuggestion('Vàng', 'gold'),
    CategorySuggestion('Hoa', 'flower'),
  ];

  static const List<CategorySuggestion> income = <CategorySuggestion>[
    CategorySuggestion('Lãi tiết kiệm', 'interest'),
    CategorySuggestion('Cổ tức', 'stock'),
    CategorySuggestion('Làm thêm', 'freelance'),
    CategorySuggestion('Cho thuê', 'rent'),
    CategorySuggestion('Hoàn tiền', 'refund'),
    CategorySuggestion('Trợ cấp', 'allowance'),
    CategorySuggestion('Được tặng', 'gifts'),
    CategorySuggestion('Đầu tư', 'invest'),
    CategorySuggestion('Công việc phụ', 'work'),
  ];

  static List<CategorySuggestion> of(CategoryKind kind) => kind == CategoryKind.income ? income : expense;
}
