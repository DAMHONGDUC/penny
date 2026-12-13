/// How a server unlock before a sync ended (PLAN.md §2.1).
enum CloudUnlockOutcome {
  unlocked,

  /// No network: nothing to sync with until the phone is back online.
  offline,
  cancelled,

  /// The device key is gone or the server no longer knows it (Face ID re-enrolled, reinstall,
  /// device removed from the account): only a new Apple / Google sign-in makes a new key.
  needsSignIn,
  failed,
}
