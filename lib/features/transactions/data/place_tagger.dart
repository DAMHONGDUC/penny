import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/platform/location_reader.dart';
import '../domain/entities/transaction_place.dart';
import '../domain/repositories/transaction_repository.dart';

/// Notes where a transaction was made without being asked. It never opens a dialog, never fails a save and never waits for one.
final class PlaceTagger {
  const PlaceTagger(this._transactions, this._permissions, {this.onTagged});

  final TransactionRepository _transactions;
  final PermissionGateway _permissions;

  /// A transaction got its place, so a screen showing it can read it again.
  final void Function(String id)? onTagged;

  /// Where the phone is now; null without the permission or a position.
  Future<TransactionPlace?> here({required String language}) async {
    if (await _permissions.status(AppPermission.location) != PermissionState.granted) return null;
    try {
      final LocationFix fix = await LocationReader.current(language: language, automatic: true);

      return TransactionPlace(name: fix.name ?? TransactionPlace.pointName(fix.latitude, fix.longitude), latitude: fix.latitude, longitude: fix.longitude);
    } catch (_) {
      // Logged by the reader; the transaction simply has no place.
      return null;
    }
  }

  /// Only for one made today: where the phone is now says nothing about another day.
  static bool fits(DateTime at) {
    final DateTime now = DateTime.now();

    return (at.year, at.month, at.day) == (now.year, now.month, now.day);
  }

  /// Fills in the place of the saved transaction [id], unless it has one. [found] is a reading already under way.
  Future<void> tag(String id, DateTime at, {required String language, Future<TransactionPlace?>? found}) async {
    if (!fits(at)) return;
    try {
      final TransactionPlace? place = await (found ?? here(language: language));

      if (place == null) return;
      await _transactions.fillPlace(id, place);
      onTagged?.call(id);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'place/tag', 'could not note the place of the transaction', error, stackTrace, <String, Object?>{'id': id});
    }
  }
}
