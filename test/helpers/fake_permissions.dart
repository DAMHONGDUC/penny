import 'package:penny/core/permissions/permission_gateway.dart';

/// Every permission granted unless a test says otherwise; records what was asked and whether Settings was opened.
final class FakePermissionGateway implements PermissionGateway {
  final Map<AppPermission, PermissionState> states = <AppPermission, PermissionState>{};
  final List<AppPermission> requested = <AppPermission>[];
  final Set<AppPermission> refusedWhenAsked = <AppPermission>{};
  int settingsOpened = 0;

  @override
  Future<PermissionState> status(AppPermission permission) async => states[permission] ?? PermissionState.granted;

  @override
  Future<bool> request(AppPermission permission) async {
    requested.add(permission);

    return states[permission] != PermissionState.denied && !refusedWhenAsked.contains(permission);
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
