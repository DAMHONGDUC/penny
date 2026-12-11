import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/logging/app_logger.dart';
import '../domain/account_gateway.dart';

/// Apple and Google through Firebase Auth's own provider flow, so no separate sign-in SDK is needed.
final class FirebaseAccountGateway implements AccountGateway {
  FirebaseAccountGateway(this._auth);

  static const String _cancelled = 'web-context-cancelled';
  static const String _appleCancelled = 'canceled';

  final FirebaseAuth _auth;

  @override
  String? get uid => _auth.currentUser?.uid;

  @override
  Stream<String?> watchUid() => _auth.authStateChanges().map((User? user) => user?.uid);

  @override
  Future<String?> signIn(AccountProvider provider) async {
    final AuthProvider authProvider = switch (provider) {
      AccountProvider.apple => AppleAuthProvider()..addScope('email'),
      AccountProvider.google => GoogleAuthProvider()..addScope('email'),
    };

    try {
      final UserCredential credential = await _auth.signInWithProvider(authProvider);
      final String? signedIn = credential.user?.uid;

      AppLogger.info(LogFlow.account, 'sign in', <String, Object?>{'provider': provider.name, 'uid': signedIn});

      return signedIn;
    } on FirebaseAuthException catch (error, stackTrace) {
      if (error.code == _cancelled || error.code == _appleCancelled) {
        AppLogger.info(LogFlow.account, 'sign in cancelled', <String, Object?>{'provider': provider.name, 'code': error.code});

        return null;
      }
      AppLogger.error(LogFlow.account, 'sign in failed', error, stackTrace, <String, Object?>{'provider': provider.name, 'code': error.code});
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.account, 'sign in failed', error, stackTrace, <String, Object?>{'provider': provider.name});
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    final String? before = uid;

    try {
      await _auth.signOut();
      AppLogger.info(LogFlow.account, 'sign out', <String, Object?>{'uid': before});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.account, 'sign out failed', error, stackTrace, <String, Object?>{'uid': before});
      rethrow;
    }
  }
}
