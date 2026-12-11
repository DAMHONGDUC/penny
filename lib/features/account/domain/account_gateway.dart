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
}
