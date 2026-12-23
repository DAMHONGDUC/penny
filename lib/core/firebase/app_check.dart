import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Proves to Firebase that a call comes from the real app: App Attest on iOS, Play Integrity on Android.
/// A debug build prints a token to add in the console instead.
abstract final class AppCheck {
  static Future<void> activate(FirebaseAppCheck check) => check.activate(
        providerApple: kDebugMode ? const AppleDebugProvider() : const AppleAppAttestWithDeviceCheckFallbackProvider(),
        providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
      );
}
