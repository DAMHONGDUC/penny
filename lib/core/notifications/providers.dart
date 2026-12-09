import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../logging/app_logger.dart';
import '../router/app_router.dart';
import '../router/app_routes.dart';
import 'local_notification_gateway.dart';
import 'notification_gateway.dart';

/// Overridden with a fake in tests.
final Provider<NotificationGateway> notificationGatewayProvider = Provider<NotificationGateway>(
  (Ref ref) => LocalNotificationGateway((String payload) => NoticeRouter.open(ref.read(routerProvider), payload)),
);

/// Where a tapped notice leads.
final class NoticeRouter {
  static void open(GoRouter router, String payload) {
    final List<String> parts = payload.split(NoticePayload.separator);

    AppLogger.info(LogFlow.notifications, 'tap', <String, Object?>{'payload': payload});
    switch (parts.first) {
      case NoticePayload.bill when parts.length >= 2:
        router.push('${AppRoutes.qrConfirm}?${AppRoutes.idParam}=${parts[1]}');
      case NoticePayload.budget:
        router.push(AppRoutes.budget);
      default:
        return;
    }
  }
}
