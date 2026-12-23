/// What was read off a bill, by Gemini or on the phone; an empty field was not found.
final class BillReading {
  const BillReading({this.shop = '', this.total, this.at, this.items = const <String>[], this.category});

  final String shop;
  final int? total;

  /// The day printed on the bill, with its hour when that is printed too.
  final DateTime? at;
  final List<String> items;

  /// Gemini's category name, used when the user's own habits have none.
  final String? category;

  bool get isEmpty => shop.isEmpty && total == null && items.isEmpty;
}
