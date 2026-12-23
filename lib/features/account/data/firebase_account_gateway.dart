import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/logging/app_logger.dart';
import '../domain/account_gateway.dart';
import 'google_account_sheet.dart';

/// Apple through Firebase Auth's provider flow, which shows the iOS sheet, or a page on Android; Google through [GoogleAccountPicker].
final class FirebaseAccountGateway implements AccountGateway {
  FirebaseAccountGateway(this._auth, this._functions, this._google);

  /// Apple's sheet or page was closed: iOS has two codes for it, Android one of its own.
  static const Set<String> _cancelled = <String>{'web-context-cancelled', 'web-context-canceled', 'canceled'};

  /// Signing in again to delete, with another account than the one signed in.
  static const String userMismatch = 'user-mismatch';

  /// The function in `firebase/functions/src/index.ts`.
  static const String deleteUserData = 'deleteUserData';

  /// Firebase Auth's provider ids.
  static const Map<String, AccountProvider> providerIds = <String, AccountProvider>{
    'apple.com': AccountProvider.apple,
    'google.com': AccountProvider.google,
  };

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;
  final GoogleAccountPicker _google;

  @override
  String? get uid => _auth.currentUser?.uid;

  @override
  Stream<String?> watchUid() => _auth.authStateChanges().map((User? user) => user?.uid);

  @override
  AccountProvider? get provider {
    for (final UserInfo info in _auth.currentUser?.providerData ?? const <UserInfo>[]) {
      final AccountProvider? match = providerIds[info.providerId];

      if (match != null) return match;
    }

    return null;
  }

  @override
  String? get email => _auth.currentUser?.email;

  static AppleAuthProvider _apple() => AppleAuthProvider()..addScope('email');

  /// Null when the user closed the Google sheet.
  Future<AuthCredential?> _googleCredential() async {
    final String? idToken = await _google.pickIdToken();

    return idToken == null ? null : GoogleAuthProvider.credential(idToken: idToken);
  }

  /// Null when the user closed the sheet; Apple's throws instead, with one of the cancelled codes.
  Future<UserCredential?> _ask(
    AccountProvider provider, {
    required Future<UserCredential> Function(AuthCredential google) withGoogle,
    required Future<UserCredential> Function(AuthProvider apple) withApple,
  }) async {
    if (provider == AccountProvider.apple) return withApple(_apple());
    final AuthCredential? google = await _googleCredential();

    return google == null ? null : withGoogle(google);
  }

  @override
  Future<String?> signIn(AccountProvider provider) async {
    try {
      final UserCredential? credential = await _ask(provider, withGoogle: _auth.signInWithCredential, withApple: _auth.signInWithProvider);

      if (credential == null) {
        AppLogger.special(LogFlow.account, 'session/signInCancelled', 'user cancelled the sign-in', <String, Object?>{'provider': provider.name});

        return null;
      }
      final String? signedIn = credential.user?.uid;

      AppLogger.special(LogFlow.account, 'session/signIn', 'signed in', <String, Object?>{'provider': provider.name, 'uid': signedIn});

      return signedIn;
    } on FirebaseAuthException catch (error, stackTrace) {
      if (_cancelled.contains(error.code)) {
        AppLogger.special(LogFlow.account, 'session/signInCancelled', 'user cancelled the sign-in', <String, Object?>{'provider': provider.name, 'code': error.code});

        return null;
      }
      AppLogger.error(LogFlow.account, 'session/signIn', 'could not sign in', error, stackTrace, <String, Object?>{'provider': provider.name, 'code': error.code});
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.account, 'session/signIn', 'could not sign in', error, stackTrace, <String, Object?>{'provider': provider.name});
      rethrow;
    }
  }

  @override
  Future<bool> deleteAccount() async {
    final User? user = _auth.currentUser;
    final AccountProvider? used = provider;

    if (user == null || used == null) throw StateError('delete needs a signed-in Apple or Google account');
    try {
      final UserCredential? credential = await _ask(used, withGoogle: user.reauthenticateWithCredential, withApple: user.reauthenticateWithProvider);

      if (credential == null) {
        AppLogger.special(LogFlow.account, 'account/deleteCancelled', 'user cancelled deleting the account', <String, Object?>{'provider': used.name});

        return false;
      }
      final String? code = credential.additionalUserInfo?.authorizationCode;

      if (credential.user?.uid != user.uid) throw const AccountMismatch();
      if (used == AccountProvider.apple && code != null) await _auth.revokeTokenWithAuthorizationCode(code);
      await _functions.httpsCallable(deleteUserData).call<Object?>();
      AppLogger.special(LogFlow.account, 'account/delete', 'account deleted', <String, Object?>{'uid': user.uid, 'provider': used.name, 'revoked': code != null});

      return true;
    } on FirebaseAuthException catch (error, stackTrace) {
      if (_cancelled.contains(error.code)) {
        AppLogger.special(LogFlow.account, 'account/deleteCancelled', 'user cancelled deleting the account', <String, Object?>{'provider': used.name, 'code': error.code});

        return false;
      }
      AppLogger.error(LogFlow.account, 'account/delete', 'could not delete the account', error, stackTrace, <String, Object?>{'provider': used.name, 'code': error.code});
      if (error.code == userMismatch) throw const AccountMismatch();
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.account, 'account/delete', 'could not delete the account', error, stackTrace, <String, Object?>{'uid': user.uid, 'provider': used.name});
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    final String? before = uid;

    try {
      await _auth.signOut();
      AppLogger.special(LogFlow.account, 'session/signOut', 'signed out', <String, Object?>{'uid': before});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.account, 'session/signOut', 'could not sign out', error, stackTrace, <String, Object?>{'uid': before});
      rethrow;
    }
    try {
      await _google.forget();
    } catch (error, stackTrace) {
      // Already signed out of Penny; Google only keeps offering the same account.
      AppLogger.error(LogFlow.account, 'google/forget', 'could not forget the Google account', error, stackTrace);
    }
  }
}
