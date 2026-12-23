import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:system_design_core/common.dart';

/// Sends what `AppLogger` reports to Firebase Crashlytics. Attached once Firebase has started; what leaves the phone is
/// the user's choice ([setEnabled]), and an error goes as [SDCrashText], without the user's records.
final class CrashlyticsReporter implements SDCrashReporter {
  const CrashlyticsReporter(this._crashlytics);

  /// Until the user switches it off in Settings.
  static const bool onByDefault = true;

  final FirebaseCrashlytics _crashlytics;

  /// Off also drops the reports still waiting on the phone.
  Future<void> setEnabled(bool enabled) async {
    await _crashlytics.setCrashlyticsCollectionEnabled(enabled);
    if (!enabled) await _crashlytics.deleteUnsentReports();
  }

  @override
  void recordError(String reason, {Object? error, StackTrace? stackTrace}) => _record(reason, error, stackTrace, fatal: false);

  @override
  void recordFatal(String reason, {Object? error, StackTrace? stackTrace}) => _record(reason, error, stackTrace, fatal: true);

  @override
  void log(String message) => unawaited(_quiet(_crashlytics.log(message)));

  @override
  void setUserId(String? uid) => unawaited(_quiet(_crashlytics.setUserIdentifier(uid ?? '')));

  void _record(String reason, Object? error, StackTrace? stackTrace, {required bool fatal}) => unawaited(
        _quiet(_crashlytics.recordError(SDCrashText.of(error ?? reason), stackTrace, reason: reason, fatal: fatal, printDetails: false)),
      );

  /// A report that cannot be sent must not become an error to report, or the two would go round for ever.
  static Future<void> _quiet(Future<void> sending) => sending.catchError((Object _) {});
}
