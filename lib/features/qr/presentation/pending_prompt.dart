import 'package:flutter_riverpod/flutter_riverpod.dart';
// Flutter's shortcuts library has a LockState too.
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../lock/providers.dart';
import '../../receipt/providers.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../providers.dart';
import 'pending_section.dart';

/// Asks "Paid X?" once Penny is back in front and unlocked after the bank app was opened.
class PendingPrompt extends ConsumerStatefulWidget {
  const PendingPrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PendingPrompt> createState() => _PendingPromptState();
}

class _PendingPromptState extends ConsumerState<PendingPrompt> {
  late final AppLifecycleListener _lifecycle;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _ask);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LockState>(lockProvider, (LockState? before, LockState after) {
      if ((before?.locked ?? false) && !after.locked) _ask();
    });
    ref.listen<bool>(receiptInboxBusyProvider, (bool? before, bool after) {
      if ((before ?? false) && !after) _ask();
    });

    return widget.child;
  }

  Future<void> _ask() async {
    final String? id = ref.read(pendingPromptProvider);

    if (id == null || _asking || ref.read(lockProvider).locked || ref.read(receiptInboxBusyProvider)) return;
    _asking = true;
    try {
      final TransactionRecord? record = await ref.read(transactionRepositoryProvider).get(id);

      ref.read(pendingPromptProvider.notifier).clear();
      if (record == null || !record.isPending || !mounted) return;
      AppLogger.info(LogFlow.qr, 'pending/ask', 'asking whether the pending payment went through', <String, Object?>{'id': id});
      final bool? paid = await AppSheet(child: PendingSheet(record: record)).show<bool>(context);

      if (!mounted || paid == null) return;
      await (paid ? PendingActions.confirm(context, ref, record) : PendingActions.reject(context, ref, record));
    } finally {
      _asking = false;
    }
  }
}
