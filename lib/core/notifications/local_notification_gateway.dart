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
  BillActionLabels? _labels;
  void Function(String payload)? _onBillPaid;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(channelId, channelName, importance: Importance.high, priority: Priority.high),
    iOS: DarwinNotificationDetails(),
  );

  /// Bill reminders add the two actions; both open the app, where the database lives.
  NotificationDetails _detailsFor(Notice notice) {
    final BillActionLabels? labels = _labels;

    if (!notice.isBill || labels == null) return _details;

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(NoticeActions.payNow, labels.payNow, showsUserInterface: true),
          AndroidNotificationAction(NoticeActions.paid, labels.paid, showsUserInterface: true),
        ],
      ),
      iOS: const DarwinNotificationDetails(categoryIdentifier: NoticeActions.billCategory),
    );
  }

  void _respond(String? payload, String? action) {
    final void Function(String payload)? paid = _onBillPaid;

    AppLogger.info(LogFlow.notifications, 'notice/respond', 'user answered a notification', <String, Object?>{'payload': payload, 'action': action});
    if (action == NoticeActions.paid && paid != null) return paid(payload ?? '');
    onTap(payload ?? '');
  }

  Future<void> _ensureReady() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    final TimezoneInfo zone = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: _categories(),
        ),
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) => _respond(response.payload, response.actionId),
    );
    final NotificationAppLaunchDetails? launch = await _plugin.getNotificationAppLaunchDetails();
    final NotificationResponse? launchResponse = launch?.notificationResponse;

    _ready = true;
    AppLogger.info(LogFlow.notifications, 'gateway/start', 'notifications are ready', <String, Object?>{'zone': zone.identifier, 'launchedByNotice': launch?.didNotificationLaunchApp});
    if (launch?.didNotificationLaunchApp ?? false) _respond(launchResponse?.payload, launchResponse?.actionId);
  }

  /// iOS takes its action labels once, at setup: a language change shows on the next launch.
  List<DarwinNotificationCategory> _categories() {
    final BillActionLabels? labels = _labels;

    if (labels == null) return const <DarwinNotificationCategory>[];

    return <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        NoticeActions.billCategory,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(NoticeActions.payNow, labels.payNow, options: <DarwinNotificationActionOption>{DarwinNotificationActionOption.foreground}),
          DarwinNotificationAction.plain(NoticeActions.paid, labels.paid, options: <DarwinNotificationActionOption>{DarwinNotificationActionOption.foreground}),
        ],
      ),
    ];
  }

  @override
  Future<void> start({BillActionLabels? labels, void Function(String payload)? onBillPaid}) async {
    _labels = labels ?? _labels;
    _onBillPaid = onBillPaid ?? _onBillPaid;
    try {
      await _ensureReady();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'gateway/start', 'could not set up notifications', error, stackTrace);
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _ensureReady();
      final bool? ios = await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true);
      final bool? android = await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      final bool granted = ios ?? android ?? false;

      AppLogger.special(LogFlow.notifications, 'permission/request', 'user answered the notification permission', <String, Object?>{'granted': granted});

      return granted;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'permission/request', 'could not ask for the notification permission', error, stackTrace);

      return false;
    }
  }

  @override
  Future<void> show(Notice notice) async {
    try {
      await _ensureReady();
      await _plugin.show(id: notice.id, title: notice.title, body: notice.body, notificationDetails: _detailsFor(notice), payload: notice.payload);
      AppLogger.info(LogFlow.notifications, 'notice/show', 'notification shown', <String, Object?>{'id': notice.id, 'payload': notice.payload});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'notice/show', 'could not show the notification', error, stackTrace, <String, Object?>{'id': notice.id});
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
        notificationDetails: _detailsFor(notice),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: notice.title,
        body: notice.body,
        payload: notice.payload,
        matchDateTimeComponents: notice.daily ? DateTimeComponents.time : null,
      );
      AppLogger.info(LogFlow.notifications, 'notice/schedule', 'notification scheduled', <String, Object?>{'id': notice.id, 'at': at.toIso8601String(), 'daily': notice.daily, 'payload': notice.payload});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'notice/schedule', 'could not schedule the notification', error, stackTrace, <String, Object?>{'id': notice.id});
    }
  }

  @override
  Future<void> cancel(int id) async {
    try {
      await _ensureReady();
      await _plugin.cancel(id: id);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.notifications, 'notice/cancel', 'could not cancel the notification', error, stackTrace, <String, Object?>{'id': id});
    }
  }
}
