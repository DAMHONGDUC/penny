import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/month_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../../transactions/providers.dart';
import '../providers.dart';

/// Starts notifications and rebuilds the bill reminders at launch and whenever the language changes,
/// so scheduled texts always match the app's language (PLAN.md §2.8 step 1).
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  Locale? _syncedFor;
  AppLocalizations? _l10n;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Locale locale = Localizations.localeOf(context);

    if (locale == _syncedFor) return;
    final bool first = _syncedFor == null;

    _syncedFor = locale;
    _l10n = AppLocalizations.of(context);
    _sync(AppLocalizations.of(context), first: first);
  }

  Future<void> _sync(AppLocalizations l10n, {required bool first}) async {
    if (first) {
      await ref.read(notificationGatewayProvider).start(labels: BillActionLabels(payNow: l10n.billActionPayNow, paid: l10n.billActionPaid), onBillPaid: _paid);
    }
    await ref.read(billReminderServiceProvider).reschedule(l10n);
  }

  /// "Paid" on a reminder (`bill:<id>:<period>`): records it here, or opens the detail when the amount is asked each time.
  Future<void> _paid(String payload) async {
    final List<String> parts = payload.split(NoticePayload.separator);
    final AppLocalizations? l10n = _l10n;
    final GoRouter router = ref.read(routerProvider);

    if (parts.length < 3 || l10n == null) return;
    final String confirm = '${AppRoutes.fixedBillDetail}?${AppRoutes.idParam}=${parts[1]}';

    try {
      final String month = MonthUtils.keyOf(DateTime.now());

      await ref.read(categoryRepositoryProvider).ensureMonth(month);
      // Either kind: the bill's own category decides what the transaction is.
      final List<Category> categories = <Category>[
        ...await ref.read(categoryRepositoryProvider).watchMonth(month, CategoryKind.expense).first,
        ...await ref.read(categoryRepositoryProvider).watchMonth(month, CategoryKind.income).first,
      ];
      final bool recorded = await ref.read(transactionActionsProvider).payBillFromNotice(parts[1], parts[2], categories: categories, l10n: l10n);

      if (recorded) {
        router.go(AppRoutes.transactions);
      } else {
        unawaited(router.push(confirm));
      }
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.fixedBills, 'notice/markPaid', 'could not mark paid from the notification', error, stackTrace, <String, Object?>{'payload': payload});
      unawaited(router.push(confirm));
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
