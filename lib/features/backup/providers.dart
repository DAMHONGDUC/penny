import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/local_backup_service.dart';
import 'domain/backup_service.dart';

final Provider<BackupService> backupServiceProvider = Provider<BackupService>((Ref ref) => LocalBackupService(ref.watch(databaseProvider)));
