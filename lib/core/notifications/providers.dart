import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/data/inbox_notification_gateway.dart';
import '../../features/notifications/providers.dart';
import '../logging/app_logger.dart';
import '../router/app_router.dart';
import '../router/app_routes.dart';
import 'local_notification_gateway.dart';
import 'notification_gateway.dart';

/// Overridden with a fake in tests.
final Provider<NotificationGateway> notificationGatewayProvider = Provider<NotificationGateway>(
  (Ref ref) => InboxNotificationGateway(
    LocalNotificationGateway((String payload) => NoticeRouter.open(ref.read(routerProvider), payload)),
    () => ref.read(inboxRepositoryProvider),
  ),
);

/// Where a tapped notice leads.
final class NoticeRouter {
  static void open(GoRouter router, String payload) {
    final List<String> parts = payload.split(NoticePayload.separator);

    AppLogger.special(LogFlow.notifications, 'notice/tap', 'user opened the app from a notification', <String, Object?>{'payload': payload});
    switch (parts.first) {
      case NoticePayload.bill when parts.length >= 2:
        router.push('${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${parts[1]}');
      case NoticePayload.budget:
        router.push(AppRoutes.budget);
      case NoticePayload.savings:
        router.push(AppRoutes.savings);
      case NoticePayload.log:
        router.push(AppRoutes.add);
      case NoticePayload.transaction when parts.length >= 2:
        router.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${parts[1]}');
      case NoticePayload.pending:
        router.push(AppRoutes.pending);
      default:
        return;
    }
  }
}
