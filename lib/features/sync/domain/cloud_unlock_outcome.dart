import '../../account/domain/account_gateway.dart';

/// How a cloud-mode unlock ended (PLAN.md §2.1).
enum CloudUnlockOutcome {
  unlocked,

  /// No network: checked on the device, writes stay off until the next server unlock.
  unlockedOffline,
  cancelled,

  /// The device key is gone or the server no longer knows it (Face ID re-enrolled, reinstall,
  /// device removed from the account): only a new Apple / Google sign-in makes a new key.
  needsSignIn,

  /// Signed in again with an account other than the one this device syncs.
  wrongAccount,
  failed;

  bool get opened => this == unlocked || this == unlockedOffline;
}

/// The server half of the cloud lock; the lock screen asks it instead of `local_auth` in cloud mode.
abstract interface class ServerUnlock {
  Future<CloudUnlockOutcome> unlock(String reason);

  /// Apple / Google sign-in with the same account, a new device key, then [unlock].
  Future<CloudUnlockOutcome> signInAgain(AccountGateway accounts, AccountProvider provider, String reason);
}
