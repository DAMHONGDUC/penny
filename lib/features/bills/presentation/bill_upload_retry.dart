import 'package:flutter_riverpod/flutter_riverpod.dart';
// Flutter's shortcuts library has a LockState too.
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../lock/providers.dart';
import '../../transactions/providers.dart';

/// Sends bill photos whose cloud upload failed when Penny opens, comes back or unlocks: the
/// storage rules need the unlock claims, so nothing is tried while locked.
class BillUploadRetry extends ConsumerStatefulWidget {
  const BillUploadRetry({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BillUploadRetry> createState() => _BillUploadRetryState();
}

class _BillUploadRetryState extends ConsumerState<BillUploadRetry> {
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _retry);
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _retry());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LockState>(lockProvider, (LockState? before, LockState after) {
      if ((before?.locked ?? false) && !after.locked) _retry();
    });

    return widget.child;
  }

  Future<void> _retry() async {
    if (_busy || ref.read(lockProvider).locked) return;
    _busy = true;
    try {
      await ref.read(billPhotoStoreProvider).retryPending();
    } finally {
      _busy = false;
    }
  }
}
