import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/inbox_notes.dart';
import 'data/local_inbox_repository.dart';
import 'domain/inbox_entry.dart';
import 'domain/inbox_repository.dart';

final Provider<InboxRepository> inboxRepositoryProvider = Provider<InboxRepository>((Ref ref) => LocalInboxRepository(ref.watch(databaseProvider)));

/// Reads the repository per call, so a service built once never holds a database that has since been closed.
final Provider<InboxNotes> inboxNotesProvider = Provider<InboxNotes>((Ref ref) => InboxNotes(() => ref.read(inboxRepositoryProvider)));

/// Newest first; what is due now. Invalidated when the app comes back, so a notice that fell due meanwhile appears.
final StreamProvider<List<InboxEntry>> inboxEntriesProvider =
    StreamProvider<List<InboxEntry>>((Ref ref) => ref.watch(inboxRepositoryProvider).watchDue(DateTime.now()));

/// The number on the bell.
final StreamProvider<int> inboxUnreadProvider = StreamProvider<int>((Ref ref) => ref.watch(inboxRepositoryProvider).watchUnread(DateTime.now()));
