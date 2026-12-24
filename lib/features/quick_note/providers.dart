import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import '../ai/providers.dart';
import '../categories/providers.dart';
import '../transactions/providers.dart';
import 'data/quick_note_reader.dart';
import 'data/repositories/local_note_message_repository.dart';
import 'domain/note_message_repository.dart';

final Provider<QuickNoteReader> quickNoteReaderProvider = Provider<QuickNoteReader>(
  (Ref ref) => QuickNoteReader(
    advisor: ref.watch(categoryAdvisorProvider),
    categories: ref.watch(readCategoriesProvider),
    ai: () => ref.read(aiGatewayProvider),
  ),
);

final Provider<NoteMessageRepository> noteMessageRepositoryProvider = Provider<NoteMessageRepository>(
  (Ref ref) => LocalNoteMessageRepository(ref.watch(databaseProvider), ref.watch(readCategoriesProvider), ref.watch(transactionRepositoryProvider)),
);
