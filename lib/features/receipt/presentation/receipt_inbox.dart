import 'package:flutter_riverpod/flutter_riverpod.dart';
// Flutter's shortcuts library has a LockState too.
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../../core/platform/share_inbox.dart';
import '../../lock/providers.dart';
import '../providers.dart';
import 'receipt_intake.dart';

/// Matches receipts shared from a bank app (PennyShare) when Penny opens or comes back, once it is unlocked.
class ReceiptInbox extends ConsumerStatefulWidget {
  const ReceiptInbox({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReceiptInbox> createState() => _ReceiptInboxState();
}

class _ReceiptInboxState extends ConsumerState<ReceiptInbox> {
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _drain);
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _drain());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LockState>(lockProvider, (LockState? before, LockState after) {
      if ((before?.locked ?? false) && !after.locked) _drain();
    });

    return widget.child;
  }

  Future<void> _drain() async {
    if (_busy || ref.read(lockProvider).locked) return;
    _busy = true;
    ref.read(receiptInboxBusyProvider.notifier).set(true);
    try {
      for (final String path in await ShareInbox.take()) {
        if (!mounted) return;
        await ReceiptIntake.fromShared(context, ref, path);
      }
    } finally {
      _busy = false;
      if (mounted) ref.read(receiptInboxBusyProvider.notifier).set(false);
    }
  }
}
