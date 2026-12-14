import 'package:cloud_firestore/cloud_firestore.dart';

/// Limits shared by the sync's batched writes.
abstract final class CloudWrite {
  /// Firestore allows 500 writes per batch; this leaves room.
  static const int batchLimit = 400;
}

/// Timestamp ⇄ DateTime for the mappers; a missing value reads as null.
final class CloudTime {
  static Timestamp? write(DateTime? value) => value == null ? null : Timestamp.fromDate(value);

  static DateTime? read(Object? value) => value is Timestamp ? value.toDate() : null;

  static DateTime readOr(Object? value, DateTime fallback) => read(value) ?? fallback;
}
