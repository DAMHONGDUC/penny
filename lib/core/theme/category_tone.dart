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
    'other': neutral,
  };

  static const int count = 9;

  static int indexOf(String iconKey) => byIcon[iconKey] ?? neutral;

  /// The tone the user picked, else the icon's; an out-of-range pick (a newer build's) falls back too.
  static int resolve(String iconKey, int? tone) => tone != null && tone >= 0 && tone < count ? tone : indexOf(iconKey);
}
