import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/platform/home_widget_bridge.dart';
import '../../core/utils/money_utils.dart';
import '../../core/utils/month_utils.dart';
import '../../l10n/app_localizations.dart';
import '../budget/providers.dart';
import '../transactions/domain/entities/month_summary.dart';
import '../transactions/providers.dart';

/// Keeps the home screen widget in step with the app: what is left this month and today's budget, in the
/// app's language. Draws nothing; sits under the router so it has the localizations. Sample data is never sent.
class HomeWidgetUpdater extends ConsumerStatefulWidget {
  const HomeWidgetUpdater({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetUpdater> createState() => _HomeWidgetUpdaterState();
}

class _HomeWidgetUpdaterState extends ConsumerState<HomeWidgetUpdater> {
  Map<String, Object>? _sent;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool demo = ref.watch(demoDataProvider);
    final MonthSummary? summary = ref.watch(monthSummaryProvider(MonthUtils.currentKey())).value;
    final TodayBudget? today = ref.watch(todayBudgetProvider);

    if (!demo && summary != null) _send(HomeWidgetValues.of(l10n, summary, today));

    return widget.child;
  }

  void _send(Map<String, Object> values) {
    if (_sent != null && mapEquals(_sent, values)) return;
    _sent = values;
    unawaited(HomeWidgetBridge.update(values));
  }
}

/// What the widget shows, as the native side reads it (`PennySnapshot` in ios/PennyWidget).
abstract final class HomeWidgetValues {
  static Map<String, Object> of(AppLocalizations l10n, MonthSummary summary, TodayBudget? today) => <String, Object>{
        'leftTitle': l10n.widgetLeftTitle,
        'left': '${MoneyUtils.format(summary.remaining)} ${l10n.currencySuffix}',
        'leftOver': summary.remaining < 0,
        'todayTitle': l10n.budgetHomeToday,
        'today': today == null ? '' : '${MoneyUtils.format(today.spent)} / ${MoneyUtils.format(today.limit)}',
        if (today != null) 'todayProgress': today.limit == 0 ? 1.0 : today.spent / today.limit,
        'todayOver': today?.isOver ?? false,
        'scan': l10n.widgetScan,
        'add': l10n.homeQuickManual,
      };
}
