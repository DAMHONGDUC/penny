import 'package:flutter/services.dart';

import '../logging/app_logger.dart';
import '../notifications/notification_gateway.dart';

/// What the app asks the OS for.
enum AppPermission {
  notifications,
  camera,
  photos,
  location,

  /// The microphone and speech recognition together.
  voice,
}

/// Where a permission stands.
enum PermissionState {
  granted,

  /// Never asked: asking shows the system dialog.
  undetermined,

  /// Refused: the system dialog will not show again, only Settings can turn it on.
  denied,
}

/// The OS permissions, behind a contract so widget tests run without the platform.
abstract interface class PermissionGateway {
  Future<PermissionState> status(AppPermission permission);

  /// Shows the system dialog when it can; true when the permission is on afterwards.
  Future<bool> request(AppPermission permission);

  /// Penny's page in the system Settings.
  Future<void> openSettings();
}

/// A small `penny/permissions` channel (iOS only for now). Elsewhere, and on any channel failure, nothing is blocked:
/// the camera and photo plugins, the location channel and the voice dialog ask for themselves, and notifications are asked through [NotificationGateway].
final class ChannelPermissionGateway implements PermissionGateway {
  ChannelPermissionGateway(this._notifications);

  static const MethodChannel _channel = MethodChannel('penny/permissions');

  final NotificationGateway _notifications;

  @override
  Future<PermissionState> status(AppPermission permission) async {
    try {
      final String? result = await _channel.invokeMethod<String>('status', permission.name);
      final PermissionState state = PermissionState.values.asNameMap()[result] ?? PermissionState.undetermined;

      AppLogger.info(LogFlow.permissions, 'system/status', 'permission state read', <String, Object?>{'permission': permission.name, 'state': state.name});

      return state;
    } on MissingPluginException {
      return permission == AppPermission.notifications ? PermissionState.undetermined : PermissionState.granted;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.permissions, 'system/status', 'could not read the permission state', error, stackTrace, <String, Object?>{'permission': permission.name});

      return PermissionState.undetermined;
    }
  }

  @override
  Future<bool> request(AppPermission permission) async {
    // Notifications go through the notification plugin, which also sets itself up on the way.
    if (permission == AppPermission.notifications) return _notifications.requestPermission();
    try {
      final bool granted = await _channel.invokeMethod<bool>('request', permission.name) ?? false;

      AppLogger.special(LogFlow.permissions, 'system/request', 'user answered a system permission', <String, Object?>{'permission': permission.name, 'granted': granted});

      return granted;
    } on MissingPluginException {
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.permissions, 'system/request', 'could not ask for the permission', error, stackTrace, <String, Object?>{'permission': permission.name});

      return false;
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      await _channel.invokeMethod<void>('openSettings');
      AppLogger.special(LogFlow.permissions, 'system/openSettings', 'phone settings opened');
    } on MissingPluginException {
      return;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.permissions, 'system/openSettings', 'could not open the phone settings', error, stackTrace);
    }
  }
}
