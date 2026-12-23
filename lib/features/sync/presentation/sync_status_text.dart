import '../../../core/utils/date_formats.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/sync_state.dart';

/// Where the sync stands, in one line: the account's row in Settings and its own screen say the same.
abstract final class SyncStatusText {
  static String of(SyncState sync, AppLocalizations l10n, {required bool android}) => switch (sync.status) {
        SyncStatus.running => l10n.syncRunning,
        SyncStatus.needsUnlock => android ? l10n.syncNeedsUnlockAndroid : l10n.syncNeedsUnlock,
        SyncStatus.failed => l10n.syncFailed,
        SyncStatus.idle || SyncStatus.off => switch (sync.lastAt) {
            final DateTime lastAt => l10n.syncLast(AppDateFormats.dayTime.format(lastAt)),
            null => l10n.syncNever,
          },
      };
}
