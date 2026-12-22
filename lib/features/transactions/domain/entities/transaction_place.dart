/// Where a transaction was made: a name, and its coordinates when it came from the phone's location.
final class TransactionPlace {
  const TransactionPlace({required this.name, this.latitude, this.longitude});

  final String name;
  final double? latitude;
  final double? longitude;

  bool get hasPoint => latitude != null && longitude != null;

  /// From stored fields: null without a name.
  static TransactionPlace? of(String? name, double? latitude, double? longitude) =>
      name == null || name.isEmpty ? null : TransactionPlace(name: name, latitude: latitude, longitude: longitude);

  /// "10.77690, 106.70090": stands in for the name when the phone could not find one, such as offline.
  static String pointName(double latitude, double longitude) => '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  @override
  bool operator ==(Object other) => other is TransactionPlace && other.name == name && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, latitude, longitude);
}
