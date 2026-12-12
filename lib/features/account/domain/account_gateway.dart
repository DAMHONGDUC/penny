/// Which provider signs the user in for cloud mode (PLAN.md §2.3).
enum AccountProvider { apple, google }

/// The signed-in account cloud mode stores data under; phone-only mode never creates one.
abstract interface class AccountGateway {
  /// The Firebase uid, or null when nobody is signed in.
  String? get uid;

  Stream<String?> watchUid();

  /// Returns the uid, or null when the user closed the sign-in sheet.
  Future<String?> signIn(AccountProvider provider);

  Future<void> signOut();

  /// The provider the signed-in account uses, or null when signed out.
  AccountProvider? get provider;

  /// App Store 5.1.1(v): sign in again, revoke Apple's token, then `deleteUserData` removes the
  /// account and its cloud data. False when the user closed the sign-in sheet. The caller signs out
  /// after leaving cloud mode, so the lock does not read it as a lost session.
  Future<bool> deleteAccount();
}

/// The account the device syncs was not the one signed in again before deleting.
final class AccountMismatch implements Exception {
  const AccountMismatch();

  @override
  String toString() => 'AccountMismatch: signed in again with another account';
}
