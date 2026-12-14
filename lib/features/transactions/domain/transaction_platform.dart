/// An app a purchase or ride was made on. Its id is what a transaction stores; the name is the brand's own.
final class TransactionPlatform {
  const TransactionPlatform(this.id, this.name, this.mark, this.color);

  final String id;
  final String name;

  /// The one or two letters on its tile.
  final String mark;

  /// The brand's colour, as ARGB.
  final int color;
}

/// The platforms offered when logging a transaction, shopping first, then rides and food.
abstract final class TransactionPlatforms {
  static const List<TransactionPlatform> all = <TransactionPlatform>[
    TransactionPlatform('shopee', 'Shopee', 'S', 0xFFEE4D2D),
    TransactionPlatform('lazada', 'Lazada', 'L', 0xFF0F146D),
    TransactionPlatform('tiktok_shop', 'TikTok Shop', 'T', 0xFF000000),
    TransactionPlatform('tiki', 'Tiki', 'Ti', 0xFF1A94FF),
    TransactionPlatform('grab', 'Grab', 'G', 0xFF00B14F),
    TransactionPlatform('xanh_sm', 'Xanh SM', 'X', 0xFF00A8A8),
    TransactionPlatform('be', 'Be', 'Be', 0xFFFFC700),
    TransactionPlatform('shopee_food', 'ShopeeFood', 'SF', 0xFFEE4D2D),
  ];

  /// The platform with [id]; null for none or for an id this build does not know.
  static TransactionPlatform? byId(String? id) => id == null ? null : all.where((TransactionPlatform p) => p.id == id).firstOrNull;
}
