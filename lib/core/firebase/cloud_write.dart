import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../logging/app_logger.dart';

/// Firestore writes land in the offline cache at once but their futures wait for the server,
/// so they are not awaited: the screen moves on and the outcome is logged when it arrives.
/// The write is passed as a function so a refused write is never started.
final class CloudWrite {
  /// Firestore allows 500 writes per batch; this leaves room.
  static const int batchLimit = 400;

  /// Set by an offline unlock (PLAN.md §2.1): the session has no fresh claims, so a write queued now
  /// would be rejected at sync and lost. Cleared by the next server unlock.
  static bool readOnly = false;

  static void send(LogFlow flow, String action, Future<void> Function() write, [Map<String, Object?> data = const <String, Object?>{}]) {
    if (readOnly) {
      AppLogger.warning(flow, '$action refused: read-only', data);
      throw const CloudReadOnlyException();
    }
    AppLogger.info(flow, action, data);
    unawaited(
      write().then(
        (void _) => AppLogger.info(flow, '$action synced', data),
        onError: (Object error, StackTrace stackTrace) => AppLogger.error(flow, '$action failed', error, stackTrace, data),
      ),
    );
  }

  /// Splits [writes] over as many batches as needed; each batch commits on its own.
  static void batched(LogFlow flow, String action, FirebaseFirestore db, List<void Function(WriteBatch batch)> writes, [Map<String, Object?> data = const <String, Object?>{}]) {
    for (int start = 0; start < writes.length; start += batchLimit) {
      final WriteBatch batch = db.batch();
      final int end = start + batchLimit < writes.length ? start + batchLimit : writes.length;

      for (final void Function(WriteBatch batch) write in writes.sublist(start, end)) {
        write(batch);
      }
      send(flow, action, batch.commit, <String, Object?>{...data, 'writes': end - start});
    }
  }
}

/// A write tried while unlocked offline; the screen shows its usual failure notice.
final class CloudReadOnlyException implements Exception {
  const CloudReadOnlyException();

  @override
  String toString() => 'CloudReadOnlyException: unlocked offline, writes wait for a server unlock';
}

/// Timestamp ⇄ DateTime for the mappers; a missing value reads as null.
final class CloudTime {
  static Timestamp? write(DateTime? value) => value == null ? null : Timestamp.fromDate(value);

  static DateTime? read(Object? value) => value is Timestamp ? value.toDate() : null;

  static DateTime readOr(Object? value, DateTime fallback) => read(value) ?? fallback;
}
