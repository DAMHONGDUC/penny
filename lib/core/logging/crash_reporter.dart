/// Contract the logger reports through; the vendor implementation is attached at startup.
abstract interface class CrashReporter {
  void report({
    required String flow,
    required String message,
    required Object error,
    required StackTrace stackTrace,
    required Map<String, Object?> data,
  });
}

/// Used until a vendor (Crashlytics) is configured, and in tests.
final class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  void report({
    required String flow,
    required String message,
    required Object error,
    required StackTrace stackTrace,
    required Map<String, Object?> data,
  }) {}
}
