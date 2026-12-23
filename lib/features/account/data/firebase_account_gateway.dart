import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/logging/app_logger.dart';
import '../domain/account_gateway.dart';

/// Apple and Google through Firebase Auth's own provider flow, so no separate sign-in SDK is needed.
final class FirebaseAccountGateway implements AccountGateway {
  FirebaseAccountGateway(this._auth, this._functions);

  static const String _cancelled = 'web-context-cancelled';
  static const String _appleCancelled = 'canceled';

  /// The function in `firebase/functions/src/index.ts`.
  static const String deleteUserData = 'deleteUserData';

  /// Firebase Auth's provider ids.
  static const Map<String, AccountProvider> providerIds = <String, AccountProvider>{
    'apple.com': AccountProvider.apple,
    'google.com': AccountProvider.google,
  };

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;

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

  static AuthProvider _authProvider(AccountProvider provider) => switch (provider) {
        AccountProvider.apple => AppleAuthProvider()..addScope('email'),
        AccountProvider.google => GoogleAuthProvider()..addScope('email'),
      };

  @override
  Future<String?> signIn(AccountProvider provider) async {
    try {
      final UserCredential credential = await _auth.signInWithProvider(_authProvider(provider));
      final String? signedIn = credential.user?.uid;

      AppLogger.special(LogFlow.account, 'session/signIn', 'signed in', <String, Object?>{'provider': provider.name, 'uid': signedIn});

      return signedIn;
    } on FirebaseAuthException catch (error, stackTrace) {
      if (error.code == _cancelled || error.code == _appleCancelled) {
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
      final UserCredential credential = await user.reauthenticateWithProvider(_authProvider(used));
      final String? code = credential.additionalUserInfo?.authorizationCode;

      if (credential.user?.uid != user.uid) throw const AccountMismatch();
      if (used == AccountProvider.apple && code != null) await _auth.revokeTokenWithAuthorizationCode(code);
      await _functions.httpsCallable(deleteUserData).call<Object?>();
      AppLogger.special(LogFlow.account, 'account/delete', 'account deleted', <String, Object?>{'uid': user.uid, 'provider': used.name, 'revoked': code != null});

      return true;
    } on FirebaseAuthException catch (error, stackTrace) {
      if (error.code == _cancelled || error.code == _appleCancelled) {
        AppLogger.special(LogFlow.account, 'account/deleteCancelled', 'user cancelled deleting the account', <String, Object?>{'provider': used.name, 'code': error.code});

        return false;
      }
      AppLogger.error(LogFlow.account, 'account/delete', 'could not delete the account', error, stackTrace, <String, Object?>{'provider': used.name, 'code': error.code});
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
  }
}
