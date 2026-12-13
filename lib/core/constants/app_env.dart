import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Which build this is: the flavor arrives as a dart-define from `env_assets/<flavor>/env.json` (make run-dev, make release-ios-prod).
abstract final class AppEnv {
  /// `dev` or `prod`; empty in a run started without the flavor's config (flutter run from the IDE).
  static const String flavor = String.fromEnvironment('FLAVOR');
}

/// The installed app's version and build number, read once from the bundle.
final FutureProvider<PackageInfo> packageInfoProvider = FutureProvider<PackageInfo>((Ref ref) => PackageInfo.fromPlatform());

/// `1.0.0 (5) · dev`: the version, the build, and the flavor when there is one.
String appVersionLabel(PackageInfo info) {
  final String version = '${info.version} (${info.buildNumber})';
  return AppEnv.flavor.isEmpty ? version : '$version · ${AppEnv.flavor}';
}
