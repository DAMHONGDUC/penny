import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Which build this is: the `ENV` field of `env_assets/<flavor>/env.json`, passed as a dart-define file
/// (make run-dev, make release-ios-prod).
abstract final class AppEnv {
  /// `dev`, `stag` or `prod`; empty in a run started without the env file (flutter run from the IDE with no define).
  static const String env = String.fromEnvironment('ENV');

  /// The iCloud link of Penny's ready-made "Ghi vào Penny" shortcut (`APPLE_PAY_SHORTCUT_URL` in env.json): one tap
  /// adds it to Shortcuts. Empty until it is published; the Apple Pay screen then falls back to the manual steps.
  static const String applePayShortcutUrl = String.fromEnvironment('APPLE_PAY_SHORTCUT_URL');
}

/// The installed app's version and build number, read once from the bundle.
final FutureProvider<PackageInfo> packageInfoProvider = FutureProvider<PackageInfo>((Ref ref) => PackageInfo.fromPlatform());

/// `DEV - 1.0.0 (5)`: the environment, then the version name and build number. A run without the env file has no
/// environment to name, so it shows the version alone.
String appVersionLabel(PackageInfo info) {
  final String version = '${info.version} (${info.buildNumber})';
  return AppEnv.env.isEmpty ? version : '${AppEnv.env.toUpperCase()} - $version';
}
