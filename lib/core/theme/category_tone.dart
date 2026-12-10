import 'package:material_ui/material_ui.dart';

/// A category's soft fill and the icon colour drawn on it.
final class CategoryTone {
  const CategoryTone(this.fill, this.icon);

  final Color fill;
  final Color icon;

  static CategoryTone lerp(CategoryTone a, CategoryTone b, double t) => CategoryTone(Color.lerp(a.fill, b.fill, t)!, Color.lerp(a.icon, b.icon, t)!);
}

/// Which tone each category icon gets; the icon itself still tells categories apart.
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

  static int indexOf(String iconKey) => byIcon[iconKey] ?? neutral;
}
