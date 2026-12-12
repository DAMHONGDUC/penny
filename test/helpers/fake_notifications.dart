import 'package:penny/core/notifications/notification_gateway.dart';

/// Records what would reach the OS.
final class FakeNotificationGateway implements NotificationGateway {
  final List<Notice> shown = <Notice>[];
  final Map<int, Notice> scheduled = <int, Notice>{};
  bool granted = true;

  @override
  Future<void> start({BillActionLabels? labels, void Function(String payload)? onBillPaid}) async {}

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> show(Notice notice) async => shown.add(notice);

  @override
  Future<void> schedule(Notice notice) async => scheduled[notice.id] = notice;

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}
