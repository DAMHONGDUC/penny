import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../logging/app_logger.dart';
import 'notification_gateway.dart';

/// flutter_local_notifications with the device time zone; inexact on Android so no exact-alarm permission is needed.
final class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway(this.onTap);

  static const String channelId = 'penny_reminders';
  static const String channelName = 'Penny';

  /// Called with the payload of a tapped notice.
  final void Function(String payload) onTap;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(channelId, channelName, importance: Importance.high, priority: Priority.high),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> _ensureReady() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    final TimezoneInfo zone = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) => onTap(response.payload ?? ''),
    );
    final NotificationAppLaunchDetails? launch = await _plugin.getNotificationAppLaunchDetails();
    final String? launchPayload = launch?.notificationResponse?.payload;

    _ready = true;
    AppLogger.info(LogFlow.notifications, 'ready', <String, Object?>{'zone': zone.identifier, 'launchedByNotice': launch?.didNotificationLaunchApp});
    if (launch?.didNotificationLaunchApp ?? false) onTap(launchPayload ?? '');
  }

  /// Starts the plugin early so a notice that launched the app is handled.
  Future<void> start() async {
    try {
      await _ensureReady();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'start failed', error, stackTrace);
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _ensureReady();
      final bool? ios = await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true);
      final bool? android = await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      final bool granted = ios ?? android ?? false;

      AppLogger.info(LogFlow.notifications, 'permission', <String, Object?>{'granted': granted});

      return granted;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'permission failed', error, stackTrace);

      return false;
    }
  }

  @override
  Future<void> show(Notice notice) async {
    try {
      await _ensureReady();
      await _plugin.show(id: notice.id, title: notice.title, body: notice.body, notificationDetails: _details, payload: notice.payload);
      AppLogger.info(LogFlow.notifications, 'show', <String, Object?>{'id': notice.id, 'payload': notice.payload});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'show failed', error, stackTrace, <String, Object?>{'id': notice.id});
    }
  }

  @override
  Future<void> schedule(Notice notice) async {
    final DateTime? at = notice.at;

    if (at == null) return show(notice);
    try {
      await _ensureReady();
      await _plugin.zonedSchedule(
        id: notice.id,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: notice.title,
        body: notice.body,
        payload: notice.payload,
      );
      AppLogger.info(LogFlow.notifications, 'schedule', <String, Object?>{'id': notice.id, 'at': at.toIso8601String(), 'payload': notice.payload});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'schedule failed', error, stackTrace, <String, Object?>{'id': notice.id});
    }
  }

  @override
  Future<void> cancel(int id) async {
    try {
      await _ensureReady();
      await _plugin.cancel(id: id);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'cancel failed', error, stackTrace, <String, Object?>{'id': id});
    }
  }
}
