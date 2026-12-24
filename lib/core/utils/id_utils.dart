import 'package:uuid/uuid.dart';

/// New record ids. Seeded defaults use fixed ids instead (see `DefaultCategories`).
final class IdUtils {
  static const Uuid _uuid = Uuid();

  static String newId() => _uuid.v4();

  /// Sorts by when it was made: for rows whose stored time, in seconds, cannot order two of them.
  static String newOrderedId() => _uuid.v7();
}
