import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/bootstrap/core_providers.dart';
import '../../core/constants/preference_keys.dart';
import '../../core/logging/app_logger.dart';
import 'domain/storage_mode.dart';

final NotifierProvider<StorageModeController, StorageMode?> storageModeProvider =
    NotifierProvider<StorageModeController, StorageMode?>(StorageModeController.new);

/// The chosen storage mode, kept in preferences (a device choice, not user data).
class StorageModeController extends Notifier<StorageMode?> {
  @override
  StorageMode? build() {
    final String? stored = ref.read(preferencesProvider).getString(PreferenceKeys.storageMode);

    return stored == null ? null : StorageMode.values.asNameMap()[stored];
  }

  Future<void> choose(StorageMode mode) async {
    final SharedPreferences preferences = ref.read(preferencesProvider);

    try {
      await preferences.setString(PreferenceKeys.storageMode, mode.name);
      state = mode;
      AppLogger.info(LogFlow.storageMode, 'choose', <String, Object?>{'mode': mode.name});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.storageMode, 'choose failed', error, stackTrace, <String, Object?>{'mode': mode.name});
      rethrow;
    }
  }
}
