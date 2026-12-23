import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Which build this is: the `ENV` field of `env_assets/<flavor>/env.json`, passed as a dart-define file
/// (make run-dev, make release-ios-prod).
abstract final class AppEnv {
  /// `dev`, `stag` or `prod`; empty in a run started without the env file (flutter run from the IDE with no define).
  static const String env = String.fromEnvironment('ENV');
}

/// The separate, free Firebase project Gemini runs on (Firebase console → Project settings → Your apps).
/// The iOS and Android apps there have a key and an id each. One left blank means reading stays on the phone.
abstract final class AiEnv {
  static const String _iosApiKey = String.fromEnvironment('AI_API_KEY');
  static const String _iosAppId = String.fromEnvironment('AI_APP_ID');
  static const String _androidApiKey = String.fromEnvironment('AI_ANDROID_API_KEY');
  static const String _androidAppId = String.fromEnvironment('AI_ANDROID_APP_ID');
  static const String senderId = String.fromEnvironment('AI_SENDER_ID');
  static const String projectId = String.fromEnvironment('AI_PROJECT_ID');

  static String get apiKey => Platform.isAndroid ? _androidApiKey : _iosApiKey;

  static String get appId => Platform.isAndroid ? _androidAppId : _iosAppId;

  static bool get isSet => apiKey != '' && appId != '' && senderId != '' && projectId != '';
}

/// The installed app's version and build number, read once from the bundle.
final FutureProvider<PackageInfo> packageInfoProvider = FutureProvider<PackageInfo>((Ref ref) => PackageInfo.fromPlatform());

/// `DEV - 1.0.0 (5)`: the environment, then the version name and build number. A run without the env file has no
/// environment to name, so it shows the version alone.
String appVersionLabel(PackageInfo info) {
  final String version = '${info.version} (${info.buildNumber})';
  return AppEnv.env.isEmpty ? version : '${AppEnv.env.toUpperCase()} - $version';
}
