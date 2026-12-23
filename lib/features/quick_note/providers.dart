import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/providers.dart';
import '../categories/providers.dart';
import '../transactions/providers.dart';
import 'data/quick_note_reader.dart';

final Provider<QuickNoteReader> quickNoteReaderProvider = Provider<QuickNoteReader>(
  (Ref ref) => QuickNoteReader(
    advisor: ref.watch(categoryAdvisorProvider),
    categories: ref.watch(readCategoriesProvider),
    ai: () => ref.read(aiGatewayProvider),
  ),
);
