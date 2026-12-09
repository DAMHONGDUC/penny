/// Every path the router knows; screens navigate by these, never by typed strings.
final class AppRoutes {
  static const String storage = '/storage';
  static const String lock = '/lock';
  static const String home = '/home';
  static const String stats = '/stats';
  static const String settings = '/settings';
  static const String add = '/add';
  static const String addCategory = '/add-category';

  /// Query parameter of [addCategory]: `expense` or `income`.
  static const String kindParam = 'kind';

  /// Gate screens; once past them the redirect sends the user home.
  static const Set<String> gates = <String>{storage, lock};
}
