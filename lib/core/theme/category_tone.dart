/// Which colour each category icon gets, by its icon key; the same colour marks it in charts.
/// The icon itself still tells categories apart.
abstract final class CategoryTones {
  static const int orange = 0;
  static const int blue = 1;
  static const int pink = 2;
  static const int violet = 3;
  static const int amber = 4;
  static const int red = 5;
  static const int teal = 6;
  static const int green = 7;
  static const int neutral = 8;
  static const int sky = 9;
  static const int lime = 10;
  static const int indigo = 11;
  static const int rose = 12;
  static const int brown = 13;
  static const int cyan = 14;
  static const int fuchsia = 15;

  static const Map<String, int> byIcon = <String, int>{
    'food': orange,
    'coffee': orange,
    'transport': blue,
    'travel': blue,
    'shopping': pink,
    'beauty': pink,
    'dating': pink,
    'housing': violet,
    'education': violet,
    'kids': violet,
    'bills': amber,
    'card': amber,
    'phone': amber,
    'health': red,
    'sport': red,
    'gifts': red,
    'entertainment': teal,
    'pets': teal,
    'savings': green,
    'salary': green,
    'bonus': green,
    'selling': green,
    'tag': neutral,
    'restaurant': orange,
    'grocery': pink,
    'fuel': blue,
    'parking': blue,
    'taxi': amber,
    'bus': blue,
    'bike': sky,
    'clothes': rose,
    'cosmetics': pink,
    'haircut': fuchsia,
    'medicine': red,
    'hospital': red,
    'insurance': indigo,
    'internet': cyan,
    'water': sky,
    'electric': amber,
    'repair': brown,
    'furniture': brown,
    'laundry': cyan,
    'movie': teal,
    'music': fuchsia,
    'game': indigo,
    'book': violet,
    'course': violet,
    'charity': rose,
    'party': fuchsia,
    'baby': violet,
    'subscription': indigo,
    'cloud': sky,
    'tax': brown,
    'loan': neutral,
    'invest': green,
    'stock': lime,
    'crypto': amber,
    'gold': amber,
    'interest': green,
    'freelance': cyan,
    'rent': violet,
    'refund': lime,
    'allowance': teal,
    'garden': lime,
    'camera': indigo,
    'hotel': blue,
    'beer': amber,
    'tea': lime,
    'cake': rose,
    'smoking': neutral,
    'work': brown,
    'flower': rose,
    'ai': fuchsia,
    'delivery': orange,
    'fastfood': orange,
    'icecream': rose,
    'vegetable': green,
    'train': blue,
    'carwash': sky,
    'toll': neutral,
    'shipping': brown,
    'shoes': rose,
    'watch': neutral,
    'computer': indigo,
    'headphones': violet,
    'tv': teal,
    'printer': neutral,
    'kitchen': brown,
    'cleaning': cyan,
    'gas': red,
    'dentist': cyan,
    'elder': brown,
    'toys': amber,
    'temple': amber,
    'stationery': blue,
    'language': indigo,
    'theater': fuchsia,
    'karaoke': fuchsia,
    'swim': sky,
    'yoga': violet,
    'football': green,
    'fee': neutral,
    'fine': red,
    'store': orange,
    'overtime': amber,
    'commission': teal,
    'tip': lime,
    'teaching': violet,
    'video': red,
    'copyright': neutral,
    'prize': amber,
    'other': neutral,
  };

  static const int count = 16;

  static int indexOf(String iconKey) => byIcon[iconKey] ?? neutral;

  /// Digits of a full ARGB hex code; six are read as an opaque RGB one.
  static const int hexLength = 8;
  static const int _rgbLength = 6;

  /// The least alpha of a custom colour (20%), so an icon is never picked away to nothing.
  static const int minAlpha = 0x33;

  /// A stored tone is an index below [count], or any colour as 0xAARRGGBB. The alpha keeps the two ranges apart.
  static bool isCustom(int? tone) => tone != null && tone >= minAlpha << 24 && tone <= 0xFFFFFFFF;

  /// [argb] as a storable tone: its alpha raised to [minAlpha] when lower.
  static int custom(int argb) => argb >> 24 < minAlpha ? (minAlpha << 24) | (argb & 0xFFFFFF) : argb;

  static String hexOf(int argb) => argb.toRadixString(16).toUpperCase().padLeft(hexLength, '0');

  /// The custom tone [hex] spells as AARRGGBB or RRGGBB; null for anything else.
  static int? parseHex(String hex) {
    final int? value = hex.length == hexLength || hex.length == _rgbLength ? int.tryParse(hex, radix: 16) : null;

    if (value == null) return null;

    return custom(hex.length == _rgbLength ? 0xFF000000 | value : value);
  }

  /// The palette index the user picked, else the icon's; a custom colour or an unknown pick falls back too.
  static int resolve(String iconKey, int? tone) => tone != null && tone >= 0 && tone < count ? tone : indexOf(iconKey);
}
