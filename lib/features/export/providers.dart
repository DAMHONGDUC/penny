import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../transactions/providers.dart';
import 'data/export_service.dart';

final Provider<ExportService> exportServiceProvider = Provider<ExportService>((Ref ref) => ExportService(ref.watch(transactionRepositoryProvider)));
