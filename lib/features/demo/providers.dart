import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../l10n/app_localizations.dart';
import '../fixed_bills/providers.dart';
import 'data/demo_seeder.dart';

final Provider<DemoActions> demoActionsProvider = Provider<DemoActions>(DemoActions.new);

/// Flips the sample-data switch; turning it on starts the demo database fresh.
final class DemoActions {
  const DemoActions(this._ref);

  final Ref _ref;

  Future<void> set(bool on, AppLocalizations l10n) async {
    await _ref.read(demoDataProvider.notifier).set(on);
    if (on) await DemoSeeder.seed(_ref.read(databaseProvider));
    await _ref.read(billReminderServiceProvider).reschedule(l10n);
  }
}
