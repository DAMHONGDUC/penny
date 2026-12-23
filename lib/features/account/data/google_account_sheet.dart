import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/logging/app_logger.dart';

/// Asks which Google account to use, and gives its ID token for Firebase Auth.
abstract interface class GoogleAccountPicker {
  /// Null when the user closed it.
  Future<String?> pickIdToken();

  /// Forgets the account, so the next sign-in asks again.
  Future<void> forget();
}

/// Google's own SDK: a sheet over the app, where Firebase Auth's provider flow opens a full page in Safari.
final class GoogleAccountSheet implements GoogleAccountPicker {
  GoogleAccountSheet({required this._clientId});

  /// The iOS client from the Firebase config file; its reversed form is a URL scheme in Info.plist.
  /// Null on Android, which reads its own from google-services.json.
  final String? _clientId;

  Future<void>? _ready;

  @override
  Future<String?> pickIdToken() async {
    try {
      await _start();
      final String? token = (await GoogleSignIn.instance.authenticate()).authentication.idToken;

      if (token == null) throw StateError('Google gave no ID token');

      return token;
    } on GoogleSignInException catch (error, stackTrace) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      AppLogger.error(LogFlow.account, 'google/pick', 'could not get the Google account', error, stackTrace, <String, Object?>{'code': error.code.name});
      rethrow;
    }
  }

  @override
  Future<void> forget() async {
    await _start();
    await GoogleSignIn.instance.signOut();
  }

  /// The SDK takes its settings once; a start that failed may be tried again.
  Future<void> _start() async {
    try {
      await (_ready ??= GoogleSignIn.instance.initialize(clientId: _clientId));
    } catch (error, stackTrace) {
      _ready = null;
      AppLogger.error(LogFlow.account, 'google/start', 'could not start Google sign-in', error, stackTrace);
      rethrow;
    }
  }
}
