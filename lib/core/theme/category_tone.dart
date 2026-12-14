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
    'other': neutral,
  };

  static const int count = 16;

  static int indexOf(String iconKey) => byIcon[iconKey] ?? neutral;

  /// The tone the user picked, else the icon's; an out-of-range pick (a newer build's) falls back too.
  static int resolve(String iconKey, int? tone) => tone != null && tone >= 0 && tone < count ? tone : indexOf(iconKey);
}
